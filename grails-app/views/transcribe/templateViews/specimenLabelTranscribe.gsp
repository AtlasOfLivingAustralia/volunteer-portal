<%@ page import="au.org.ala.volunteer.FieldCategory; au.org.ala.volunteer.TemplateField; au.org.ala.volunteer.DarwinCoreField" %>
<sitemesh:parameter name="useFluidLayout" value="${true}"/>
<g:applyLayout name="digivol-task" model="${pageScope.variables}">
<head>
    <title><cl:pageTitle title="${(validator) ? 'Validate' : 'Expedition'} ${taskInstance?.project?.name}" /></title>
</head>
<content tag="templateView">
    <div class="container-fluid">
        <g:set var="collectionEventInsitutionCode"
               value="${taskInstance?.project?.collectionEventLookupCollectionCode ?: taskInstance?.project.featuredOwner}"/>

        <asset:javascript src="gmaps" asset-defer=""/>


        <div class="row mb-3">
            <div class="col-md-8">
                <div class="card h-100">
                    <div class="card-body">
                        <g:set var="multimedia" value="${taskInstance.multimedia.first()}"/>
                        <g:imageViewer multimedia="${multimedia}" height="600"/>
                    </div>
                </div>
            </div>

            <div class="col-md-4">
                <div class="card mb-3">
                    <div class="card-body">
                        <div id="institutionLogo"></div>

                        <div class="transcribeSectionHeaderLabel">Specimen Information</div>
                        <ul class="list-group list-group-flush mb-3">
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-semibold">Institution:</span>
                                    <span class="text-end" id="institutionCode">${recordValues?.get(0)?.institutionCode}</span>
                                </div>
                            </li>
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-semibold">Project:</span>
                                    <span class="text-end">${taskInstance?.project?.name}</span>
                                </div>
                            </li>
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-semibold">Catalogue No.:</span>
                                    <span class="text-end fw-mono">${recordValues?.get(0)?.catalogNumber}</span>
                                </div>
                            </li>
                            <li class="list-group-item">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-semibold">Taxa:</span>
                                    <span class="text-end">${recordValues?.get(0)?.scientificName}</span>
                                </div>
                            </li>
                            <g:hiddenField name="recordValues.0.basisOfRecord" class="basisOfRecord"
                                           id="recordValues.0.basisOfRecord"
                                           value="${recordValues?.get(0)?.basisOfRecord ?: TemplateField.findByFieldTypeAndTemplate(DarwinCoreField.basisOfRecord, template)?.defaultValue}"/>
                        </ul>

                        <div class="mb-1">
                            <button type="button" class="btn btn-sm btn-outline-secondary btnCopyFromPreviousTask" href="#task_selector"
                                    style="">Copy values from a previous task</button>
                            <cl:helpText customStyle="margin-top: 0.3rem;">
                                Clicking this button will allow you to select a previously transcribed task to copy values from
                            </cl:helpText>
                        </div>

                        <div class="mt-2" style="display: none;">
                            <div id="task_selector">
                                <div id="task_selector_content">
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="card mb-3">
                    <div class="card-body">
                        <div class="mb-1">
                            <g:set var="allTextField"
                                   value="${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.occurrenceRemarks)}"/>
                            <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. ${allTextField?.label ?: "Transcribe All Text"}</span><br />
                            <span class="small text-muted"><i class="bi bi-info-lg me-1" aria-hidden="true"></i> Record exactly what appears in the labels so we have a searchable reference for them</span>
                        </div>

                        <cl:hr size="1"/>

                        <div class="mb-1">
                            <label for="recordValues.0.occurrenceRemarks" class="form-label fw-semibold">All text</label>
                            <cl:helpText>
                                ${allTextField?.helpText ?: "Transcribe all text as it appears in the labels"}
                            </cl:helpText>
                        </div>

                        <g:textArea class="col-md-12 form-control mb-2" name="recordValues.0.occurrenceRemarks"
                                    value="${recordValues?.get(0)?.occurrenceRemarks}"
                                    id="recordValues.0.occurrenceRemarks"
                                    rows="4"/>

                        <div class="btn-group btn-group-sm mb-3" role="group">
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&deg;"
                                    title="Insert a degree symbol"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&#39;"
                                    title="Insert an apostrophe (minutes) symbol"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&quot;"
                                    title="Insert a quote (seconds) symbol"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&#x2642;"
                                    title="Insert the male gender symbol"></button>
                            <button type="button" class="btn btn-sm btn-outline-secondary insert-symbol-button" symbol="&#x2640;"
                                    title="Insert the female gender symbol"></button>
                        </div>

                        <div class="mb-1">
                            <label for="recordValues.0.verbatimLocality" class="form-label fw-semibold">Verbatim Locality</label>
                            <cl:helpText>
                                Enter (or cut and paste from the box above) the locality information into this box.
                            </cl:helpText>
                        </div>

                        <textarea class="form-control" name="recordValues.0.verbatimLocality" rows="2"
                                  class="verbatimLocality noAutoComplete"
                                  id="recordValues.0.verbatimLocality">${recordValues?.get(0)?.verbatimLocality}</textarea>

                    </div>
                </div>
            </div>
        </div>

        <g:hiddenField name="recordValues.0.eventID" class="eventID" id="recordValues.0.eventID"
                       value="${recordValues?.get(0)?.eventID ?: TemplateField.findByFieldTypeAndTemplate(DarwinCoreField.eventID, template)?.defaultValue}"/>
        <g:hiddenField name="recordValues.0.locationID" class="locationID" id="recordValues.0.locationID"
                       value="${recordValues?.get(0)?.locationID ?: TemplateField.findByFieldTypeAndTemplate(DarwinCoreField.locationID, template)?.defaultValue}"/>

        <div class="card mb-3 transcribeSection">
            <div class="card-body">
                <div class="row transcribeSectionHeader">
                    <div class="col-md-12 mb-1">
                        <span class="transcribeSectionHeaderLabel"><g:sectionNumber />. Collection Event</span>
                        <span class="small text-muted"><i class="bi bi-info-lg ms-2 me-1" aria-hidden="true"></i> A collecting event is a unique combination of who (collector), when (date) and where (locality) a specimen was collected</span>
                        <a class="closeSectionLink" href="#">Shrink</a>
                    </div>
                </div>

                <div class="transcribeSectionBody">
                    <div class="card shadow-sm mb-3">
                        <div class="card-header py-2 px-3 d-flex justify-content-between align-items-center">
                            <span class="fw-semibold small">Step 1 - Enter Collector and Event Date</span>
                        </div>
                        <div class="card-body p-3">
                            <div class="row">
                                <div class="col-md-2 fw-semibold">
                                    ${TemplateField.findByTemplateAndFieldType(template, DarwinCoreField.recordedBy)?.label ?: "Collector(s)"}
                                </div>
                                <div class="col-md-10">
                                    <div class="row">
                                        <g:each in="${0..3}" var="idx">
                                            <div class="col-md-3 mb-2">
                                                <input type="text" name="recordValues.${idx}.recordedBy" maxlength="200"
                                                       class="form-control recordedBy autocomplete"
                                                       id="recordValues.${idx}.recordedBy"
                                                       value="${recordValues[idx]?.recordedBy?.encodeAsHTML()}"/>&nbsp;
                                                <g:hiddenField name="recordValues.${idx}.recordedByID" class="recordedByID"
                                                               id="recordValues.${idx}.recordedByID"
                                                               value="${recordValues[idx]?.recordedByID?.encodeAsHTML()}"/>
                                            </div>
                                        </g:each>
                                    </div>
                                </div>
                            </div>

                            <div class="row">
                                <div class="col-md-12">
                                    <g:renderFieldBootstrap fieldType="${DarwinCoreField.eventDate}" recordValues="${recordValues}"
                                                            task="${taskInstance}" labelClass="col-md-2" valueClass="col-md-3"/>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card shadow-sm mb-3">
                        <div class="card-header py-2 px-3 d-flex justify-content-between align-items-center">
                            <span class="fw-semibold small">Step 2 - Collection Event or Location</span>
                        </div>
                        <div class="card-body p-3">
                            <div class="mb-3">
                                <blockquote><i class="bi bi-info-lg ms-2 me-1" aria-hidden="true"></i> You have three options; a) Search for an existing collection event or b) Search for an existing locality, or c) Create a new locality</blockquote>
                            </div>

                            <div class="mb-3">
                                <div class="row col-md-6">
                                    <div class="col-12 col-sm-6 col-md-4 fw-semibold">Find existing collection event</div>
                                    <div class="col-12 col-sm-6 col-md-8">
                                        <button type="button" class="btn btn-sm btn-outline-secondary" id="show_collection_event_selector">Collection Event Search</button>
                                    </div>
                                </div>
                            </div>

                            <div class="mb-3">
                                <div class="row col-md-6">
                                    <div class="col-12 col-sm-6 col-md-4 fw-semibold">Find existing locality</div>
                                    <div class="col-12 col-sm-6 col-md-8">
                                        <button type="button" class="btn btn-sm btn-outline-secondary" id="showLocalitySelector">Locality Search</button>
                                    </div>
                                </div>
                            </div>

                            <div class="mb-3">
                                <div class="row col-md-6">
                                    <div class="col-12 col-sm-6 col-md-4 fw-semibold">Create a new locality</div>
                                    <div class="col-12 col-sm-6 col-md-8">
                                        <button type="button" class="btn btn-sm btn-outline-secondary" id="btnGeolocate">
                                            <asset:image src="digivol-map-marker.svg" class="btn-icon-svg" alt=""/> Mapping tool
                                        </button>
                                    </div>
                                </div>
                            </div>

                            <div class="row mb-2">
                                <div class="col-md-6">
                                    <g:renderFieldBootstrap fieldType="${DarwinCoreField.locality}"
                                                            recordValues="${recordValues}"
                                                            task="${taskInstance}" labelClass="col-md-4" valueClass="col-md-8"/>
                                </div>

                                <div class="col-md-6">
                                    <g:renderFieldBootstrap fieldType="${DarwinCoreField.stateProvince}"
                                                            recordValues="${recordValues}" task="${taskInstance}"
                                                            labelClass="col-md-4"
                                                            valueClass="col-md-8"/>
                                </div>
                            </div>

                            <div class="row mb-2">
                                <div class="col-md-6">
                                    <g:renderFieldBootstrap fieldType="${DarwinCoreField.decimalLatitude}"
                                                            recordValues="${recordValues}" task="${taskInstance}"
                                                            labelClass="col-md-4"
                                                            valueClass="col-md-8"/>
                                </div>

                                <div class="col-md-6">
                                    <g:renderFieldBootstrap fieldType="${DarwinCoreField.country}"
                                                            recordValues="${recordValues}"
                                                            task="${taskInstance}" labelClass="col-md-4" valueClass="col-md-8"/>
                                </div>
                            </div>

                            <div class="row mb-2">
                                <div class="col-md-6">
                                    <g:renderFieldBootstrap fieldType="${DarwinCoreField.decimalLongitude}"
                                                            recordValues="${recordValues}" task="${taskInstance}"
                                                            labelClass="col-md-4"
                                                            valueClass="col-md-8"/>
                                </div>

                                <div class="col-md-6">
                                    <g:renderFieldBootstrap fieldType="${DarwinCoreField.coordinateUncertaintyInMeters}"
                                                            recordValues="${recordValues}" task="${taskInstance}"
                                                            labelClass="col-md-4"
                                                            valueClass="col-md-8"/>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <g:renderFieldCategorySection category="${FieldCategory.miscellaneous}" task="${taskInstance}"
                                      recordValues="${recordValues}" title="Miscellaneous"
                                      description="This section is for a range of fields. Many labels will not contain information for any or all of these fields."/>

        <g:renderFieldCategorySection category="${FieldCategory.identification}" task="${taskInstance}"
                                      recordValues="${recordValues}" title="Identification"
                                      description="If a label contains information on the name of the organism then record the name and associated information in this section"/>
    </div>
</content>
<asset:script>

    $("#show_collection_event_selector").click(function(e) {
        e.preventDefault();
        showCollectionEventSelector();
    });

    $("#showLocalitySelector").click(function(e) {
        e.preventDefault();
            showLocalitySelector();
    });

    function showLocalitySelector() {
        var verbatimLocality = $('#recordValues\\.0\\.verbatimLocality').val();
        verbatimLocality = verbatimLocality.replace(/(\r\n|\n|\r)/gm, ' ');
        var contentUrl = "${createLink(controller: 'locality', action: 'searchFragment', params: [taskId: taskInstance.id])}&verbatimLocality=" + encodeURIComponent(verbatimLocality);
        bvp.showModal({
            url: contentUrl,
            size: 'large',
            title: 'Find Existing Collecting Event'
        });
    }

    function showCollectionEventSelector() {
        if (checkFindCollectionEventAvailability()) {
            var queryParams = "";
            for (i = 0; i < 4; i++) {
              queryParams += "&collector" + i + "=" + encodeURIComponent($('#recordValues\\.' + i + '\\.recordedBy').val());
            }
            queryParams += '&eventDate=' + encodeURIComponent($('#recordValues\\.0\\.eventDate').val());
            var contentUrl = "${createLink(controller: 'collectionEvent', action: 'searchFragment', params: [taskId: taskInstance.id])}" + queryParams;

            bvp.showModal({
                url: contentUrl,
                size: 'extra-large',
                hideHeader: false,
                title: 'Find Existing Collecting Event',
                onShown: function() {
                }
            });

        } else {
            alert("You must first enter either a date or at least one collector!")
        }
    }

    function checkFindCollectionEventAvailability() {
        var hasCollector = false;
        $("input[name$='recordedBy']").each(function (e) {
            if (this.value != null && this.value != '') {
                hasCollector = true;
            }
        });

        var hasDate = false;
        $("input[name$='eventDate']").each(function (e) {
            if (this.value != null && this.value != '') {
                hasDate = true;
            }
        });

        if (hasCollector || hasDate) {
            return true;
        }

      return false;
    }

    function disableSection(classSelector) {
        $(classSelector + " :input").attr("disabled", "true");
        $(classSelector).css("opacity","0.5");
    }

    function enableSection(classSelector) {
        $(classSelector + " :input").removeAttr("disabled");
        $(classSelector).css("opacity","1");
    }

    function renderLocalityDescription(locality) {
        var s = "";

        if (locality.locality) {
            s += "<em>" + locality.locality + "</em>";
        }

        if (locality.township) {
            if (s) s += ', ';
            s+= locality.township;
        }

        if (locality.state) {
            if (s) s += ', ';
            s+= locality.state;
        }

        if (locality.country) {
            if (s) s += ', ';
            s += locality.country;
        }

        s += " (" + locality.longitude + ", " + locality.latitude + ")";

        return s;
    }


    function updateBindStatus() {
        var eventId = getFieldValue("eventID");
        if ($.isNumeric(eventId)) {
            updateEventBindStatus(eventId)
            return;
        }
        var localityId = getFieldValue("locationID");
        if ($.isNumeric(localityId)) {
            updateLocalityBindStatus(localityId);
        }
    }

    function updateLocalityBindStatus(externalLocalityId) {

        if($.isNumeric(externalLocalityId)) {
            // its an external event id need to extract from server...
            var url = "${createLink(controller: 'locality', action: 'getLocalityJSON')}?externalLocalityId=" + externalLocalityId;
            $.ajax(url).done(function (locality) {
                var localityDesc = '<span>' + renderLocalityDescription(locality) + '</span>';
                var html = "This specimen is linked with an existing Locality: <br/>" + localityDesc + '<span style="float:right"><a href="#" id="unlinkLocality">Undo</a></span>'
                $("#boundLocality").html(html).css("display","block");
                $("#unlinkLocality").click(function(e) {
                    e.preventDefault();
                    bindToLocality(null);
                });
                disableSection(".collectionEventSection");
                disableSection(".newLocalitySection");
            });
        } else {
            $("#boundLocality").css("display","none");
            enableSection(".collectionEventSection");
            enableSection(".newLocalitySection");
        }
    }


    function updateEventBindStatus(externalEventId) {

        if($.isNumeric(externalEventId)) {
            // its an external event id
            // need to extract from server...
            var url = "${createLink(controller: 'collectionEvent', action: 'getCollectionEventJSON')}?externalCollectionEventId=" + externalEventId + "&institutionCode=${collectionEventInsitutionCode}";
            $.ajax(url).done(function (collectionEvent) {
                var eventDesc = '<span>' + renderLocalityDescription(collectionEvent) + '<br/>' + collectionEvent.collector + " (" + collectionEvent.eventDate + ")";
                var html = "This specimen is linked with an existing collection event: <br/>" + eventDesc + '</span><span style="float:right"><a href="#" id="unlinkCollectionEvent">Undo</a></span>'
                $("#boundCollectionEvent").html(html).css("display","block");
                $("#unlinkCollectionEvent").click(function(e) {
                    e.preventDefault();
                    bindToCollectionEvent(null);
                });
                disableSection(".existingLocalitySection");
                disableSection(".newLocalitySection");
            });
        } else {
            $("#boundCollectionEvent").css("display","none");
            enableSection(".existingLocalitySection");
            enableSection(".newLocalitySection");
        }
    }

    function clearLocalityFields() {
        setFieldValue("locality", "");
        setFieldValue("stateProvince", "");
        setFieldValue("decimalLatitude", "");
        setFieldValue("country", "");
        setFieldValue("decimalLongitude");
        setFieldValue("coordinateUncertaintyInMeters", "");
    }

    function bindToCollectionEvent(externalEventId) {
        if (externalEventId == null) {
            setFieldValue('eventID', "");
            setFieldValue('locationID', "");
            updateEventBindStatus(null);
        } else {
            var url = "${createLink(controller: 'collectionEvent', action: 'getCollectionEventJSON')}?externalCollectionEventId=" + externalEventId + "&institutionCode=${collectionEventInsitutionCode}";
            $.ajax(url).done(function (collectionEvent) {
                clearLocalityFields();
                setFieldValue('eventID', collectionEvent.externalEventId);
                setFieldValue('locationID', collectionEvent.externalLocalityId);
                updateEventBindStatus(collectionEvent.externalEventId);
            });
        }
    }

    function bindToLocality(localityId) {
        if (localityId == null) {
            setFieldValue('locationID', "");
            updateLocalityBindStatus(null);
        } else {
            var url = "${createLink(controller: 'locality', action: 'getLocalityJSON')}?localityId=" + localityId;
            $.ajax(url).done(function (locality) {
                clearLocalityFields();
                setFieldValue('locationID', locality.externalLocalityId)
                updateLocalityBindStatus(locality.externalLocalityId);
            });
        }
    }

    function setFieldValue(fieldName, value) {
        var id = "recordValues\\.0\\." + fieldName;
        $("#" + id).val(value);
    }

    function getFieldValue(fieldName) {
      var id = "recordValues\\.0\\." + fieldName;
      return $("#" + id).val();
    }

    updateBindStatus();

</asset:script>

</g:applyLayout>