<%@ page import="au.org.ala.volunteer.AchievementDescription" %>
<!doctype html>
<html>
<head>
    <meta name="layout" content="digivol-main"/>
    <meta name="section" content="home"/>
    <title><cl:pageTitle title="About"/></title>
    <content tag="selectedNavItem">bvp</content>
    <style>
    a[name]:before {
        display: block;
        content: " ";
        margin-top: -83px;
        height: 83px;
        visibility: hidden;
    }
    </style>
</head>
<body>

<cl:headerContent title="${message(code: 'default.about.label', default: 'About DigiVol')}" hideTitle="true">
    <%
        pageScope.crumbs = [
        ]
    %>

    <!-- Page Header -->
    <header class="my-2 pb-2">
        <h1 class="h2 fw-bold mb-1">About DigiVol</h1>
        <p class="text-secondary mb-0">
            Crowdsourced biodiversity digitisation in collaboration with the Australian Museum and the Atlas of Living Australia.
        </p>
    </header>
</cl:headerContent>

<section class="main-content">
    <div class="container pb-4 pb-lg-5">

        <!-- Sticky ScrollSpy Section Navbar -->
        <nav id="aboutScrollspyNav"
             aria-label="About DigiVol sections"
             class="navbar navbar-expand bg-white border rounded-3 shadow-sm px-2 py-2 mb-4 sticky-top"
             style="top: 75px; z-index: 1020;">
            <ul class="nav nav-pills flex-nowrap overflow-auto gap-1 w-100">
                <li class="nav-item">
                    <a class="nav-link py-1 px-3 text-nowrap" href="#what-is-digivol">What is DigiVol?</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link py-1 px-3 text-nowrap" href="#why-capture-this-data">Why Capture This Data</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link py-1 px-3 text-nowrap" href="#submit-an-expedition">Submit an Expedition</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link py-1 px-3 text-nowrap" href="#useful-references">Useful References</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link py-1 px-3 text-nowrap" href="#how-can-i-help">How can I help?</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link py-1 px-3 text-nowrap" href="#examples">Examples</a>
                </li>
            </ul>
        </nav>

        <div class="row">


                <section id="what-is-digivol" class="card border-0 shadow-sm mb-4" style="scroll-margin-top: 9rem;">
                    <div class="card-body p-4">
                        <h2 class="h5 fw-bold text-uppercase tracking-wide mb-3">What is DigiVol?</h2>
                        <p>
                            DigiVol is a crowdsourcing platform that was developed by the Australian Museum in collaboration with the Atlas of Living Australia.
                        </p>
                        <p>
                            DigiVol is used by many institutions around the world as a way of combining the efforts of many volunteers to digitise their data.
                        </p>
                        <p>
                            This data may be in the form of museum object labels, field notebooks and diaries, recording sheets, registers or photographs.
                        </p>
                        <p>
                            There are many ways of extracting information or data from images depending on what the end use will be. Some data can be extracted from museum labels and
                            field notebooks by transcribing (or typing out) the handwritten words. Other forms of collecting data may be by tagging images or identifying animals and
                            their behaviour in the images.
                        </p>
                        <p class="mb-0">
                            DigiVol uses several approaches of data collection in its website. Online volunteers are presented with tutorials to help them get started in joining a
                            project (virtual expedition).
                        </p>
                    </div>
                </section>

                <section id="why-capture-this-data" class="card border-0 shadow-sm mb-4" style="scroll-margin-top: 9rem;">
                    <div class="card-body p-4">
                        <h2 class="h5 fw-bold text-uppercase tracking-wide mb-3">Why Capture This Data</h2>
                        <p>
                            Capturing data into a digital form is important as it helps researchers to have access to data that can be used for a whole variety of studies.
                        </p>
                        <p>
                            An example of this is by helping scientists and planners better understand, utilise, manage and conserve biodiversity. They can use data extracted from museum specimen labels and field note books for many uses, including:
                        </p>
                        <ul class="list-group list-group-flush mb-3">
                            <li class="list-group-item px-0 py-2">
                                <i class="bi bi-check2-circle text-primary me-2"></i>
                                Understanding the relationships between species (important in determining potential agricultural pests or potential medical applications);
                            </li>
                            <li class="list-group-item px-0 py-2">
                                <i class="bi bi-check2-circle text-primary me-2"></i>
                                The distribution of species (for understanding how best to conserve individual species or ecosystems);
                            </li>
                            <li class="list-group-item px-0 py-2">
                                <i class="bi bi-check2-circle text-primary me-2"></i>
                                Identification of species from morphological or genetic characters (for example being able to identify birds involved in aircraft incidents).
                            </li>
                        </ul>
                        <p>
                            This data, once captured, becomes available through a broad range of mechanisms that make it accessible to the scientific and broader communities. These mechanisms might include websites such as:
                        </p>
                        <ul class="list-group list-group-flush mb-0">
                            <li class="list-group-item px-0 py-2">
                                <a href="http://australianmuseum.net.au/research-and-collections" class="text-decoration-none">
                                    <i class="bi bi-box-arrow-up-right text-secondary me-2"></i>
                                    Individual institutions collections and associated databases
                                </a>
                            </li>
                            <li class="list-group-item px-0 py-2">
                                <a href="https://www.ala.org.au/" class="text-decoration-none">
                                    <i class="bi bi-box-arrow-up-right text-secondary me-2"></i>
                                    The Atlas of Living Australia
                                </a>
                            </li>
                            <li class="list-group-item px-0 py-2">
                                <a href="https://www.gbif.org/" class="text-decoration-none">
                                    <i class="bi bi-box-arrow-up-right text-secondary me-2"></i>
                                    The Global Biodiversity Information Facility
                                </a>
                            </li>
                        </ul>
                    </div>
                </section>

                <section id="submit-an-expedition" class="card border-0 shadow-sm mb-4" style="scroll-margin-top: 9rem;">
                    <div class="card-body p-4">
                        <h2 class="h5 fw-bold text-uppercase tracking-wide mb-3">Submit an Expedition</h2>
                        <p>
                            DigiVol is open to any institution or individual who has a project that would be well suited to DigiVol volunteers.
                        </p>
                        <p>
                            Any proposed expedition will need to conform to an existing DigiVol template (fields may be added or removed) or have sufficient funds to enable the development of a new task template.
                        </p>
                        <p class="mb-0">
                            If you are interested in posting an expedition on DigiVol and you have material that would be suitable please contact us
                            (<a href="mailto:${grailsApplication.config.getProperty('grails.contact.emailAddress', String)}" class="text-decoration-none">${grailsApplication.config.getProperty('grails.contact.emailAddress', String)}</a>).
                        </p>
                    </div>
                </section>

                <section id="useful-references" class="card border-0 shadow-sm mb-4" style="scroll-margin-top: 9rem;">
                    <div class="card-body p-4">
                        <h2 class="h5 fw-bold text-uppercase tracking-wide mb-3">Useful references</h2>

                        <div class="embed-responsive embed-responsive-16by9 col-12 mb-3">
%{--                            <iframe class="embed-responsive-item" src="https://www.youtube.com/embed/x9404is3RJ8"></iframe>--}%
                            <iframe height="355" width="100%" src="https://www.youtube.com/embed/x9404is3RJ8?si=cEGknwu1wmgG_zYD" title="YouTube video player"
                                    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
                                    referrerpolicy="strict-origin-when-cross-origin"
                                    allowfullscreen></iframe>
                        </div>

                        <h3 class="h6 fw-bold mb-2">Papers</h3>
                        <ul class="list-group list-group-flush mb-2">
                            <li class="list-group-item px-0 py-2">
                                <a href="http://bioscience.oxfordjournals.org/content/early/2015/02/19/biosci.biv005.abstract" class="text-decoration-none">
                                    <i class="bi bi-box-arrow-up-right text-secondary me-2"></i>
                                    Accelerating the Digitization of Biodiversity Research Specimens through Online Public Participation
                                </a>
                            </li>
                            <li class="list-group-item px-0 py-2">
                                <a href="http://mwa2015.museumsandtheweb.com/paper/transcribing-between-the-lines-crowd-sourcing-historic-data-collection/" class="text-decoration-none">
                                    <i class="bi bi-box-arrow-up-right text-secondary me-2"></i>
                                    Transcribing between the lines: crowd-sourcing historic data collection
                                </a>
                            </li>
                        </ul>

                        <h3 class="h6 fw-bold mb-2">Resources</h3>
                        <ul class="list-group list-group-flush mb-0">
                            <li class="list-group-item px-0 py-2">
                                <a href="http://australianmuseum.net.au/digivol" class="text-decoration-none">
                                    <i class="bi bi-box-arrow-up-right text-secondary me-2"></i>
                                    Australian Museum DigiVol resources
                                </a>
                            </li>
                        </ul>
                    </div>
                </section>

                <section id="how-can-i-help" class="card border-0 shadow-sm mb-4" style="scroll-margin-top: 9rem;">
                    <div class="card-body p-4">
                        <h2 class="h5 fw-bold text-uppercase tracking-wide mb-3">How can I help?</h2>
                        <h3 class="h6 fw-bold mb-2">Become an online volunteer</h3>
                        <p>
                            Anyone can become a DigiVol volunteer, all you need is a computer, internet access and an email address.
                        </p>
                        <p>
                            To become a volunteer you must register on DigiVol before you can join an expedition. To do so you need to provide your email address and a few details
                            <cl:loginLink>here</cl:loginLink>. By registering you will be given access to DigiVol and associated forums. You
                            will also receive occasional updates and newsletters.
                        </p>

                        <h3 class="h6 fw-bold mb-2">How to get started</h3>
                        <p>
                            Once you have registered, you can join any expedition in the list on the front page of the website. After choosing an expedition, click on the 'Get
                            Started' button.
                        </p>
                        <p>
                            When you do this, you will be presented with your first task. For museum specimen labels you will see a picture of a specimen and its labels and you will
                            need to transcribe the information from the labels into the set of fields in the template below the image. Each expedition has a tutorial attached that
                            explains the process and how to fill out the template. We HIGHLY recommend that all users read the tutorial for an expedition before starting transcribing.
                        </p>
                        <p>
                            Once you have completed filling out the template of your task, click 'Submit for validation' and you can go to your next task. You can transcribe as many
                            or as few tasks as you like.
                        </p>
                        <p>
                            If you have any questions about a task you can visit the discussion forums or contact us by email. To see your progress and your contribution you can visit
                            your 'Notebook' through the 'My Profile' tab.
                        </p>

                        <h3 class="h6 fw-bold mb-2">What happens next</h3>
                        <p>
                            When an expedition is finished, the tasks will be validated by an experienced volunteer. The data will then be returned to the institution, checked and
                            processed. Data can then be uploaded to the relevant data sharing portal such as Atlas of Living Australia (<a href="https://www.ala.org.au/" target="_blank">https://www.ala.org.au/</a>), where it can be used
                            by the general public and the research community.
                        </p>
                    </div>
                </section>

                <section id="examples" class="card border-0 shadow-sm mb-4" style="scroll-margin-top: 9rem;">
                    <div class="card-body p-4">
                        <h2 class="h5 fw-bold text-uppercase tracking-wide mb-3">Examples</h2>
%{--                        <p>--}%
%{--                            <asset:image src="digivol-example.png" class="img-fluid"/>--}%
%{--                        </p>--}%
                        <div id="bvp-example-screens" class="carousel carousel-dark slide" data-bs-interval="false">
                            <div class="carousel-indicators">
                                <button type="button" data-bs-target="#bvp-example-screens" data-bs-slide-to="0" class="active" aria-current="true" aria-label="Slide 1"></button>
                                <button type="button" data-bs-target="#bvp-example-screens" data-bs-slide-to="1" aria-label="Slide 2"></button>
                                <button type="button" data-bs-target="#bvp-example-screens" data-bs-slide-to="2" aria-label="Slide 3"></button>
                            </div>
                            <div class="carousel-inner">
                                <div class="carousel-item active">
                                    <asset:image src="getInvolved/bvp_example_fieldnotes.png" class="d-block w-100" alt="Example of a DigiVol field notes expedition"/>
                                </div>
                                <div class="carousel-item">
                                    <asset:image src="getInvolved/bvp_example_specimen.png" class="d-block w-100" alt="Example of a DigiVol specimen expedition"/>
                                </div>
                                <div class="carousel-item">
                                    <asset:image src="getInvolved/bvp_example_wildlifespotter.png" class="d-block w-100" alt="Example of a DigiVol wildlife spotter expedition"/>
                                </div>
                            </div>
                            <button class="carousel-control-prev" type="button" data-bs-target="#bvp-example-screens" data-bs-slide="prev">
                                <span class="carousel-control-prev-icon" aria-hidden="true"></span>
                                <span class="visually-hidden">Previous</span>
                            </button>
                            <button class="carousel-control-next" type="button" data-bs-target="#bvp-example-screens" data-bs-slide="next">
                                <span class="carousel-control-next-icon" aria-hidden="true"></span>
                                <span class="visually-hidden">Next</span>
                            </button>
                        </div>

                    </div>
                </section>

        </div>
    </div>
</section>
<asset:script>
    new bootstrap.ScrollSpy(document.body, {
        target: '#aboutScrollspyNav',
        offset: 150
    });
</asset:script>
</body>
</html>
