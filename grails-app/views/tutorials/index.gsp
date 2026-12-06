<%@ page contentType="text/html;charset=UTF-8" %>

<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="entityName" value="${message(code: 'user.label')}"/>
    <title><cl:pageTitle title="${message(code: 'default.tutorials.label', default: 'Tutorials')}"/></title>
</head>
<body>

<cl:headerContent hideTitle="true" selectedNavItem="tutorials">

    <!-- Header Section with Search and Filter Controls -->
    <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center mb-4 gap-3">
        <div>
            <h1 class="fw-bold mb-1">${message(code: 'default.tutorials.label', default: 'Tutorials')}</h1>
            <p class="text-secondary mb-0">Browse tutorials published by participating institutions.</p>
        </div>

        <div class="d-flex gap-2">
            <!-- Search Bar -->
            <div class="input-group">
                <span class="input-group-text bg-white border-end-0 text-muted"><i class="bi bi-search" aria-hidden="true"></i></span>
                <input type="text" class="form-control border-start-0 ps-0" placeholder="Search Institutions..." id="search-institutions">
                <label class="visually-hidden" for="search-institutions">Search Institutions</label>
            </div>

            <!-- Filter Dropdown -->
            <label>
                <select name="sort" id="institution-sort" class="form-select w-auto">
                    <option value="name" selected>Sort by Name</option>
                    <option value="most">Most Tutorials</option>
                </select>
            </label>
        </div>
    </div>

</cl:headerContent>

<div class="container py-5">
    <!-- Cards Grid -->
    <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-4 g-4 institution-list">

        <!-- Featured Card: DigiVol Administration -->
        <div class="col">
            <div class="card h-100 rounded-3 shadow-sm org-card digivol-admin featured border-0">
                <div class="card-body d-flex flex-column justify-content-between p-4">
                    <div class="mb-4">
                        <asset:image class="institution-logo-parent" src="digivol-logo-email.png" style="max-height: 45px; width: auto;" alt="DigiVol Administration Tutorials"/>
                    </div>
                    <div>
                        <h5 class="card-title fw-semibold text-white mb-2">
                            <a href="#" data-bs-toggle="modal" data-bs-target="#tutorialsModal" data-institution-id="admin" class="text-white text-decoration-none stretched-link">DigiVol Administration</a>
                        </h5>
                        <web:badge class="bg-white text-danger fw-medium">
                            <i class="bi bi-book-fill me-1" aria-hidden="true"></i><span class="tutorial-count">${tutorialAdminCount}</span> tutorials
                        </web:badge>
                    </div>
                </div>
            </div>
        </div>

        <g:each in="${tutorialGroups}" var="institution">
            <div class="col">
                <div class="card h-100 rounded-3 shadow-sm org-card bg-white">
                    <div class="logo-container">
                        <img class="institution-logo-parent" src="<cl:institutionLogoUrl id="${institution.id}"/>" alt="${institution.name}">
                    </div>
                    <div class="card-body d-flex flex-column justify-content-between p-4">
                        <h5 class="card-title fw-semibold text-dark fs-6 mb-3">
                            <a href="#" data-bs-toggle="modal" data-bs-target="#tutorialsModal" data-institution-id="${institution.id}" class="text-dark text-decoration-none stretched-link">${institution.name}</a>
                        </h5>
                        <div>
                            <web:badge class="bg-primary-subtle text-primary border border-primary-subtle fw-medium">
                                <i class="bi bi-book-fill me-1" aria-hidden="true"></i> <span class="tutorial-count">${institution.tutorials.size()}</span> tutorial<g:if test="${institution.tutorials.size() > 1}">s</g:if>
                            </web:badge>
                        </div>
                    </div>
                </div>
            </div>
        </g:each>

    </div>
</div>

<g:render template="tutorialListModal"/>

<asset:script>
    <g:set var="baseUrl" value="${grailsApplication.config.getProperty('server.url', String) + grailsApplication.config.getProperty('images.urlPrefix', String) }"/>
    const BASE_URL = "${baseUrl + "tutorials/"}";

    document.addEventListener('DOMContentLoaded', function () {
        const queryParams = new URLSearchParams(window.location.search);
        const selectedInstitutionId = queryParams.get('institutionId') || queryParams.get('institution');
        const searchInput = document.getElementById('search-institutions');
        const institutionCards = document.querySelectorAll('.org-card');
        const tutorialsModal = document.getElementById('tutorialsModal');
        const tutorialSearchInput = document.getElementById('tutorial-search');
        const institutionSortSelect = document.getElementById('institution-sort');

        searchInput.addEventListener('input', function () {
            const filter = searchInput.value.toLowerCase();

            institutionCards.forEach(card => {
                const institutionName = card.querySelector('.card-title a').textContent.toLowerCase();
                if (institutionName.includes(filter)) {
                    card.parentElement.style.display = ''; // Show the card
                } else {
                    card.parentElement.style.display = 'none'; // Hide the card
                }
            });
        });

        // Populate modal content when opened from a card trigger.
        tutorialsModal.addEventListener('show.bs.modal', function (event) {
            const trigger = event.relatedTarget;
            if (!trigger) {
                return;
            }
            const card = trigger.closest('.org-card');
            const institutionName = trigger.textContent.trim();
            const tutorialCount = card ? card.querySelector('.badge')?.textContent.trim() : '';
            const institutionLogoElement = card ? card.querySelector('.institution-logo-parent') : null;
            tutorialSearchInput.value = ''; // Clear the search input in the modal

            // Set the modal content
            document.getElementById('tutorialsModalLabel').textContent = institutionName;
            if (institutionLogoElement) {
                document.getElementById('institution-logo').src = institutionLogoElement.src;
            }
            document.getElementById('tutorial-count').textContent = tutorialCount;

            // Get the list of institutions via ajax call to the server
            const institutionId = trigger.getAttribute('data-institution-id');
            const queryParam = 'institutionId=' + encodeURIComponent(institutionId);
            fetch('${createLink(controller: "tutorials", action: "tutorialListForInstitution")}?' + queryParam)
                .then(response => response.json())
                .then(tutorials => {
                    const tutorialListContainer = document.querySelector('#tutorial-list');
                    tutorialListContainer.innerHTML = ''; // Clear existing tutorials
                    let tutorialTemplate = document.getElementById('tutorial-template').innerHTML;
                    tutorials.forEach(tutorial => {
                        let listItem = document.createElement('div');
                        listItem.innerHTML = tutorialTemplate
                            .replace('{{tutorial_title}}', tutorial.name)
                            .replace('{{tutorial_description}}', tutorial.description)
                            .replace('{{tutorial_url}}', BASE_URL + tutorial.filename);
                        tutorialListContainer.appendChild(listItem.firstElementChild);
                    });
                });
        });

        tutorialSearchInput.addEventListener('input', function () {
            const filter = tutorialSearchInput.value.toLowerCase();
            const tutorialList = document.getElementById('tutorial-list');
            const tutorialItems = tutorialList.querySelectorAll('.list-group-item');
            tutorialItems.forEach(item => {
                const title = item.querySelector('h6').textContent.toLowerCase();
                if (title.includes(filter)) {
                    item.style.removeProperty('display');
                } else {
                    item.style.setProperty('display', 'none', 'important');
                }
            });
        });

        institutionSortSelect.addEventListener('change', function () {
            const sortBy = institutionSortSelect.value;
            const cardsArray = Array.from(institutionCards);
            // Remove digiVol admin card from sorting
            const digivolAdminCard = cardsArray.find(card => card.classList.contains('digivol-admin'));
            if (digivolAdminCard) {
                cardsArray.splice(cardsArray.indexOf(digivolAdminCard), 1);
            }

            if (sortBy === 'name') {
                cardsArray.sort((a, b) => {
                    const nameA = a.querySelector('.card-title a').textContent.toLowerCase();
                    const nameB = b.querySelector('.card-title a').textContent.toLowerCase();
                    return nameA.localeCompare(nameB);
                });
            } else if (sortBy === 'most') {
                cardsArray.sort((a, b) => {
                    const countA = parseInt(a.querySelector('.badge .tutorial-count').textContent.trim());
                    const countB = parseInt(b.querySelector('.badge .tutorial-count').textContent.trim());
                    return countB - countA; // Descending order
                });
            }

            // Re-append sorted cards to the container
            const container = document.querySelector('.institution-list');
            // Clear the container first
            container.innerHTML = '';
            // Append the digivol admin card first if it exists
            if (digivolAdminCard) {
                container.appendChild(digivolAdminCard.parentElement);
            }
            cardsArray.forEach(card => container.appendChild(card.parentElement));

        });

        if (selectedInstitutionId) {
            const selectedInstitutionLink = document.querySelector('a[data-institution-id="' + selectedInstitutionId + '"]');
            if (selectedInstitutionLink) {
                selectedInstitutionLink.click();
            }
        }

    });

</asset:script>


</body>
</html>
