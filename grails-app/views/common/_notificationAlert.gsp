<div id="domain-alert-container" class="domain-alert" aria-live="polite">
    <div id="domain-alert" class="alert alert-${style} alert-dismissible ${initiallyVisible ? '' : 'd-none'} p-0 overflow-hidden" role="alert">
        <!-- Optional Alert Header/Padding -->
        <div class="p-3 pb-0">
            <h4 id="alert-title" class="alert-heading fw-bold">${alertTitle}</h4>
            <p id="alert-description" class="mb-3">${alertDescription}</p>
            <button type="button" class="btn-close position-absolute top-0 end-0" aria-label="Close"></button>
        </div>

        <!-- Flush List Group inside Alert -->
        <g:if test="${attachedBean}">
            <g:hasErrors bean="${attachedBean}">
                <ul class="list-group list-group-flush">
                <al:renderErrors attachedBean="${attachedBean}" style="${style}"/>
                </ul>
            </g:hasErrors>
        </g:if>
        <g:if test="${alertList}">
            <ul class="list-group list-group-flush">
                <g:each in="${alertList}" var="item">
                    <li class="list-group-item list-group-item-${style}">${item}</li>
                </g:each>
            </ul>
        </g:if>
    </div>
</div>