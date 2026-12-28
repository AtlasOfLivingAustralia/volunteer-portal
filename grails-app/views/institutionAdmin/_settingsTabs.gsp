<ul class="nav nav-tabs mb-4" aria-label="Institution settings">
    <li class="nav-item">
        <g:if test="${activeTab == 'general'}">
            <g:link controller="institutionAdmin" action="edit" id="${institutionInstance.id}" class="nav-link active" aria-current="page">General Settings</g:link>
        </g:if>
        <g:else>
            <g:link controller="institutionAdmin" action="edit" id="${institutionInstance.id}" class="nav-link">General Settings</g:link>
        </g:else>
    </li>
    <g:if test="${institutionInstance?.isApproved}">
        <li class="nav-item">
            <g:if test="${activeTab == 'logo'}">
                <g:link controller="institutionAdmin" action="logo" id="${institutionInstance.id}" class="nav-link active" aria-current="page">Logo</g:link>
            </g:if>
            <g:else>
                <g:link controller="institutionAdmin" action="logo" id="${institutionInstance.id}" class="nav-link">Logo</g:link>
            </g:else>
        </li>
    </g:if>
</ul>
