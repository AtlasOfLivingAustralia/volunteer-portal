<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title><cl:pageTitle title="Image Viewer"/></title>
    <asset:link rel="shortcut icon" href="favicon.ico" type="image/x-icon"/>

    <asset:stylesheet src="digivol" />
    <asset:stylesheet src="image-viewer"/>
    <style type="text/css">

    button:disabled {
        opacity: 0.4;
        filter: alpha(opacity=40);
    / / msie
    }

    button[disabled]:hover {
        opacity: 0.4;
        filter: alpha(opacity=40);
    / / msie
    }

    .imageviewer-controls {
        top: 10px !important;
    }

    </style>

</head>

<body>
<div class="container-fluid">
    <div id="imageViewerHeader">
        <div class="row">
            <div class="col-12">
                <h4>${taskInstance?.project?.featuredLabel} - ${taskInstance?.externalIdentifier}</h4>
                <cl:messages/>
            </div>
        </div>

        <div class="row" style="margin-bottom: 10px">

            <div class="col-sm-9" id="journalPageButtons">
                <button class="btn btn-sm btn-outline-secondary" id="showPreviousJournalPage"
                        title="displays page in new window" ${prevTask ? '' : 'disabled="true"'}>
                    <i class="bi bi-arrow-left" aria-hidden="true"></i> Show previous
                </button>
                <button class="btn btn-sm btn-outline-secondary" id="showNextJournalPage"
                        title="displays page in new window" ${nextTask ? '' : 'disabled="true"'}>
                    Show next <i class="bi bi-arrow-right" aria-hidden="true"></i>
                </button>
                <button class="btn btn-sm btn-outline-secondary" id="rotateImage" title="Rotate the page 180 degrees">
                    Rotate&nbsp;<i class="bi bi-arrow-clockwise" aria-hidden="true"></i>
                </button>
                <button class="btn btn-sm btn-secondary" id="closeWindow" title="Close this window">
                    <i class="bi bi-x-lg" aria-hidden="true"></i> Close
                </button>
            </div>

            <div class="col-sm-3">
                <g:if test="${sequenceNumber >= 0}">
                    <web:badge badge="neutral" class="float-end">Sequence number: ${sequenceNumber}</web:badge>
                </g:if>
            </div>

        </div>
    </div>

    <div class="row">
        <div class="col-sm-12">
            <div id="imageWell" class="card">
                <div class="card-body">
                    <g:each in="${taskInstance?.multimedia}" var="multimedia" status="i">
                        <g:if test="${!multimedia.mimeType || multimedia.mimeType.startsWith('image/')}">
                            <g:imageViewer multimedia="${multimedia}" hidePinImage="${true}"
                                           hideShowInOtherWindow="${true}"/>
                        </g:if>
                    </g:each>
                </div>
            </div>
        </div>
    </div>
</div>
<asset:javascript src="digivol" />
<asset:javascript src="image-viewer" asset-defer=""/>

<asset:script type="text/javascript">

            $(document).ready(function () {

                $("#showPreviousJournalPage").click(function (e) {
                    e.preventDefault();
                    <g:if test="${prevTask}">
    var uri = "${createLink(controller: 'task', action: 'showImage', id: prevTask.id)}"
                    window.open(uri, "journalWindow");
</g:if>
    });

    $("#showNextJournalPage").click(function (e) {
        e.preventDefault();
    <g:if test="${nextTask}">
        var uri = "${createLink(controller: 'task', action: 'showImage', id: nextTask.id)}"
                    window.open(uri, "journalWindow");
    </g:if>
    });

    $("#closeWindow").click(function (e) {
        window.close();
    });

    $("#rotateImage").click(function (e) {
        e.preventDefault();
        rotateImage();
//                    $("#image-container img").toggleClass("rotate-image");
    });

    $(window).resize(function(e) {
        adjustHeight();
    });

    setupPanZoom();
    adjustHeight();

});

function adjustHeight() {
    var headerHeight = $("#imageViewerHeader").height();
    var newHeight = $(window).height() - headerHeight - 50;
    $("#image-container").css("height", newHeight +"px");
    $("#image-container img").panZoom('notifyResize');
}

var imageRotation = 0;

function rotateImage() {
    var image = $("#image-container img")
    if (image) {
        imageRotation += 90;
        if (imageRotation >= 360) {
            imageRotation = 0;
        }

        var height = $("#image-container").height();

        $.ajax("${createLink(controller: 'transcribe', action: 'imageViewerFragment', params: [multimediaId: taskInstance?.multimedia ? taskInstance.multimedia.first().id : null])}&height=" + height +"&rotate=" + imageRotation + "&hideShowInOtherWindow=true&hidePinImage=true").done(function(html) {
                        $("#image-parent-container").replaceWith(html);
                        setupPanZoom();
                    });

                }
            }

</asset:script>

<!-- JS resources-->
<asset:deferredScripts/>

</body>
</html>
