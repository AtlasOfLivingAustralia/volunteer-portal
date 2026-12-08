<%@ page import="au.org.ala.volunteer.Project" %>
<!doctype html>
<html>
<head>
    <meta name="layout" content="digivol-projectSettings"/>
    <cl:googleMapsScript callback="onGmapsReady"/>
</head>

<body class="continer">


<content tag="pageTitle">Map</content>

<content tag="adminButtonBar">
</content>

<g:set var="initZoom" value="${projectInstance.mapInitZoomLevel ?: 3}"/>
<g:set var="initLatitude" value="${projectInstance.mapInitLatitude ?: -27.76133033947936}"/>
<g:set var="initLongitude" value="${projectInstance.mapInitLongitude ?: 134.47265649999997}"/>

<g:form method="post" name="updateForm" action="updateMapSettings">

    <g:hiddenField name="id" value="${projectInstance?.id}"/>
    <g:hiddenField name="version" value="${projectInstance?.version}"/>
    <g:hiddenField name="formType" value="${Project.EDIT_SECTION_MAP}" />

    <div class="mb-3 form-check form-switch">
        <g:checkBox name="showMap" class="form-check-input" role="switch"
                    checked="${projectInstance.showMap}"/>
        <label for="showMap" class="form-check-label fw-semibold">Show the map on the expedition landing page</label>
    </div>

    <div class="alert alert-warning">
        Position the map to how you would like it to appear on the project home page
    </div>

    <div class="row">
        <div class="col-12">
            <div class="img-thumbnail thumbnail">
                <div id="recordsMap"></div>
            </div>
        </div>
        <div class="col-12">
                <div class="mb-3">
                    <label class="form-label fw-semibold" for="mapZoomLevel">Zoom</label>
                    <input type="range" class="form-range" min="1" max="20" step="1" name="mapZoomLevel" id="mapZoomLevel"
                           value="${initZoom}"/>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold" for="mapLatitude">Center Latitude</label>
                    <g:textField name="mapLatitude" class="form-control" value="${initLatitude}"/>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold" for="mapLongitude">Center Longitude</label>
                    <g:textField name="mapLongitude" class="form-control" value="${initLongitude}"/>
                </div>

            <div class="mb-3">

            </div>
        </div>
    </div>
    <content tag="pageFooter">
        <g:submitButton class="save btn btn-primary" name="update" onclick="document.updateForm.submit();"
                        value="${message(code: 'default.button.update.label', default: 'Update')}"/>
    </content>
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
