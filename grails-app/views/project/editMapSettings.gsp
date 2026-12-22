<%@ page import="au.org.ala.volunteer.Project" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="expeditions">
    <title><cl:pageTitle title="Edit Expedition ${projectInstance.name}"/></title>
    <cl:googleMapsScript callback="onGmapsReady"/>
</head>

<body>

<cl:adminHeaderContent title="Edit Expedition" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'project', action: 'manage'), label: message(code: 'default.project.manage', default: 'Manage Expeditions')],
                [link: createLink(controller: 'project', action: 'index', id: projectInstance.id), label: projectInstance.name]
        ]
    %>
    <g:render template="/project/settingsHeader" model="[projectInstance: projectInstance]"/>
</cl:adminHeaderContent>

<g:set var="initZoom" value="${projectInstance.mapInitZoomLevel ?: 3}"/>
<g:set var="initLatitude" value="${projectInstance.mapInitLatitude ?: -27.76133033947936}"/>
<g:set var="initLongitude" value="${projectInstance.mapInitLongitude ?: 134.47265649999997}"/>

<cl:globalErrors bean="${projectInstance}"/>

<g:form method="post" name="updateForm" action="updateMapSettings">

    <g:hiddenField name="id" value="${projectInstance?.id}"/>
    <g:hiddenField name="version" value="${projectInstance?.version}"/>
    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_MAP}"/>

    <section class="card shadow-sm">
        <h2 class="card-header bg-light fs-6 fw-bold mb-0">Map settings</h2>
        <div class="card-body">
            <div class="mb-3 form-check form-switch">
                <g:checkBox name="showMap" class="form-check-input" role="switch"
                            checked="${projectInstance.showMap}"/>
                <label for="showMap" class="form-check-label">Show the map on the expedition landing page</label>
            </div>

            <div class="row g-4">
                <div class="col-xl-8">
                    <div class="img-thumbnail thumbnail mb-1">
                        <div id="recordsMap"></div>
                    </div>
                    <blockquote class="small">
                        <i class="bi bi-info-lg me-2" aria-hidden="true"></i> Position the map to how you would like it to appear on the expedition home page
                    </blockquote>
                </div>
                <div class="col-xl-4">
                    <div class="mb-3">
                        <label class="form-label fw-bold" for="mapZoomLevel">Zoom</label>
                        <input type="range" class="form-range" min="1" max="20" step="1" name="mapZoomLevel" id="mapZoomLevel"
                               value="${initZoom}"/>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-bold" for="mapLatitude">Center Latitude</label>
                        <g:textField name="mapLatitude" class="form-control" value="${initLatitude}"/>
                    </div>

                    <div>
                        <label class="form-label fw-bold" for="mapLongitude">Center Longitude</label>
                        <g:textField name="mapLongitude" class="form-control" value="${initLongitude}"/>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <div class="d-flex align-items-center gap-3 mt-4">
        <g:submitButton class="btn btn-primary px-4" name="update"
                        value="${message(code: 'default.button.update.label', default: 'Update')}"/>
    </div>
</g:form>

<asset:script type='text/javascript'>

    var mapListenerActive = true;

    $(document).ready(function () {
        bvp.suppressEnterSubmit();

        $(document).on('change', '#showMap', function () {
            $("#updateForm").submit();
        });

        $("#btnNext").click(function (e) {
            e.preventDefault();
            bvp.submitWithWebflowEvent($(this));
        });

        let map;

        async function initMap() {
            const position = { lat: ${initLatitude}, lng: ${initLongitude} };
            const { Map } = await google.maps.importLibrary("maps");

            map = new Map(document.getElementById("recordsMap"), {
                scaleControl: false,
                zoom: ${initZoom},
                center: position,
                mapId: "EXP_MAP",
                minZoom: 1,
                streetViewControl: false,
                gestureHandling: "greedy",
                mapTypeControl: false,
                zoomControl: true,
                mapTypeId: google.maps.MapTypeId.ROADMAP
            });

            map.addListener('zoom_changed', function () {
                if (mapListenerActive) {
                    updateFieldsFromMap();
                }
            });

            map.addListener('center_changed', function () {
                if (mapListenerActive) {
                    updateFieldsFromMap();
                }
            });
        }

        if (gmapsReady) {
            initMap();
        } else {
            $(window).one('digivol.gmapsReady', initMap);
        }
        updateMapDisplay();

        function updateFieldsFromMap() {
            const zoomLevel = map.getZoom();
            $("#mapZoomLevel").val(zoomLevel);

            const center = map.getCenter();
            $("#mapLatitude").val(center.lat());
            $("#mapLongitude").val(center.lng());
        }

        function updateMapDisplay() {
            if ($("#showMap").attr("checked")) {
                $("#mapPositionControls").css("opacity", "1");
            } else {
                $("#mapPositionControls").css("opacity", "0.2");
            }
        }

        $('#mapZoomLevel').on('input', function () {
            mapListenerActive = false;
            map.setZoom(parseInt(this.value));
            mapListenerActive = true;
        });
    });

</asset:script>
</body>
</html>
