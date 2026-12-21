<sitemesh:parameter name="useFluidLayout" value="${true}"/>
<g:applyLayout name="digivol-task" model="${pageScope.variables}">
<head>
    <title><cl:pageTitle title="Expedition ${taskInstance?.project?.name}"/></title>
</head>
<content tag="templateView">
    <div class="container-fluid">
        <g:if test="${isPreview}">
            <p>The external editor will appear here when an assigned task is opened.</p>
        </g:if>
        <g:elseif test="${isReadonly || validator || pageController != 'transcribe'}">
            <p>The external editor is not available in this view. Results are held by the external provider.</p>
        </g:elseif>
        <g:else>
            <div id="external-editor-message" role="status">Opening the external editor...</div>
            <iframe id="external-editor" title="External transcription editor" referrerpolicy="no-referrer"
                    style="display:none;width:100%;height:900px;border:0"></iframe>
            <p>Save your work in the external editor before submitting this task.</p>
        </g:else>
    </div>
</content>
<g:if test="${!isPreview && !isReadonly && !validator && pageController == 'transcribe'}">
    <asset:script>
        $(function () {
            $.ajax({
                url: "${raw(createLink(controller: 'transcribe', action: 'launchExternalEditor', id: taskInstance.id))}",
                method: "POST",
                dataType: "json"
            }).done(function (result) {
                $("#external-editor").attr("src", result.editorUrl).show();
                $("#external-editor-message").text("");
            }).fail(function () {
                $("#external-editor-message").text("The editor could not open. Reload this task to try again.");
            });
        });
    </asset:script>
</g:if>
</g:applyLayout>
