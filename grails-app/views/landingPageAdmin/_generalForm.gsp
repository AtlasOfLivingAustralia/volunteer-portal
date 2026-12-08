<g:form action="save" name="generalForm" method="POST" >
    <g:hiddenField name="id" value="${landingPageInstance?.id}" />

    <div class="mb-3 form-group required">
       <label for="title" class="form-label fw-semibold"><g:message code="landingPage.title.label" default="Title"/></label>
       <g:field name="title" type="text" class="form-control ${hasErrors(bean: landingPageInstance, field: 'title', 'is-invalid')}" value="${landingPageInstance.title}" required="required"/>
       <cl:fieldError bean="${landingPageInstance}" field="title"/>
    </div>

    <div class="mb-3 form-group required">
        <label for="shortUrl" class="form-label fw-semibold"><g:message code="landingPage.shortUrl.label" default="Title"/></label>
        <g:field name="shortUrl" type="text" class="form-control ${hasErrors(bean: landingPageInstance, field: 'shortUrl', 'is-invalid')}" value="${landingPageInstance.shortUrl}" required="required"/>
        <cl:fieldError bean="${landingPageInstance}" field="shortUrl"/>
    </div>

    <div class="mb-3 form-check">
            <g:checkBox name="enabled" class="form-check-input ${hasErrors(bean: landingPageInstance, field: 'enabled', 'is-invalid')}" checked="${landingPageInstance?.enabled}"/>
            <label for="enabled" class="form-label fw-semibold"><g:message code="landingPage.enabled.label" default="Is this landing page enabled?"/></label>
            <cl:fieldError bean="${landingPageInstance}" field="enabled"/>
    </div>

    <div class="mb-3">
        <label for="bodyCopy" class="form-label fw-semibold"><g:message code="landingPage.bodyCopy.label" default="Description"/></label>
        <g:textArea name="bodyCopy" rows="10" class="mce form-control ${hasErrors(bean: landingPageInstance, field: 'bodyCopy', 'is-invalid')}" placeholder="Markdown..." value="${landingPageInstance.bodyCopy}"/>
        <cl:fieldError bean="${landingPageInstance}" field="bodyCopy"/>
    </div>

   <div class="mb-3">
       <label for="imageAttribution" class="form-label fw-semibold">
           <g:message code="landingPage.imageAttribution" default="Image Attribution Text" />
       </label>
       <g:field name="imageAttribution" type="text" class="form-control ${hasErrors(bean: landingPageInstance, field: 'imageAttribution', 'is-invalid')}" value="${landingPageInstance.imageAttribution}" />
       <cl:fieldError bean="${landingPageInstance}" field="imageAttribution"/>
   </div>

    <div class="mb-3">
        <label class="form-label fw-semibold" for="projectType"><g:message code="landingPage.projectType.label" default="Description"/></label>
            <g:select name="projectType" from="${projectTypes}" value="${landingPageInstance.projectType?.id}"
                      optionValue="label" optionKey="id" class="form-select ${hasErrors(bean: landingPageInstance, field: 'projectType', 'is-invalid')}"/>
            <cl:fieldError bean="${landingPageInstance}" field="projectType"/>
    </div>

    <content tag="pageFooter">
%{--        <g:actionSubmit class="save btn btn-primary" action="save" value="${message(code: 'default.button.save.label', default: 'Save')}"/>--}%
        <g:submitButton class="save btn btn-primary" name="save" onclick="document.getElementById('generalForm').submit();" value="${message(code: 'default.button.save.label', default: 'Save')}"/>
    </content>

</g:form>

<asset:javascript src="tinymce-simple" asset-defer=""/>
