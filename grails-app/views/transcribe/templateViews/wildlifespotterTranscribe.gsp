<%@ page import="au.org.ala.volunteer.AutoValidationType; au.org.ala.volunteer.Picklist; au.org.ala.volunteer.FieldCategory; au.org.ala.volunteer.TemplateField; au.org.ala.volunteer.DarwinCoreField" %>
<sitemesh:parameter name="useFluidLayout" value="${true}"/>
<g:applyLayout name="digivol-task" model="${pageScope.variables}">
    <head>
        <title><cl:pageTitle title="${(validator) ? 'Validate' : 'Expedition'} ${taskInstance?.project?.name}" /></title>
        <asset:stylesheet src="wildlifespotter.css"/>
    </head>
    <content tag="templateView">
        <div id="ct-container" >

            <g:set var="wsParams" value="${template.viewParams2}" />
            <g:set var="viewParams" value="${template.viewParams}" />

            <div class="row position-relative-xl">

                    <div id="ct-image-span" class="col-12 col-xl-6">
                        <div id="ct-image-well" class="card">
                            <div class="card-body">
                                <g:each in="${taskInstance.multimedia}" var="multimedia" status="i">
                                    <g:if test="${!multimedia.mimeType || multimedia.mimeType.startsWith('image/')}">
                                        <g:imageViewer multimedia="${multimedia}"/>
                                    </g:if>
                                </g:each>
                                <g:render template="/transcribe/cameraTrapImageSequence"/>

                                <div style="margin-top:10px" class="text-center">
                                    <markdown:renderHtml><g:message code="wildlifespotter.sequenceImages.helpText" /></markdown:renderHtml>
                                </div>
                            </div>
                        </div>
                        <div class="card my-3">
                            <div class="card-header"><h3 class="card-title pt-2">Classification Status</h3></div>
                            <div class="card-body">
                                <div id="classification-status-no-animals-selected">
                                    <div class="form-group">
                                        <div class="col-sm-12">
                                            <div class="checkbox">
                                                <label>
                                                    <input type="checkbox" id="btn-animals-present" name="recordValues.0.noAnimalsVisible"
                                                           value="yes" ${'yes' == recordValues[0]?.noAnimalsVisible ? 'checked' : ''}> There's no animal in view
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="form-group">
                                        <div class="col-sm-12">
                                            <div class="checkbox">
                                                <label>
                                                    <input type="checkbox" id="btn-problem-image" name="recordValues.0.problemWithImage"
                                                           value="yes" ${'yes' == recordValues[0]?.problemWithImage ? 'checked' : ''}> There's a problem with this image
                                                </label>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div id="classification-status-animals-selected" style="display: none;"></div>
                                <div class="text-end mt-3">
                                    <g:if test="${!validator}">
                                        <button type="button" id="btnSave"
                                                class="btn btn-primary bvp-submit-button">${message(code: 'default.button.save.short.label', default: 'Submit')}</button>
                                    </g:if>
                                    <g:else>
                                        <button type="button" id="btnValidate"
                                                class="btn btn-success bvp-submit-button ${validator ? '' : 'd-none'}">
                                            ${message(code: 'default.button.validate.label', default: 'Submit validation')}
                                        </button>
                                    </g:else>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div id="ct-question-span" class="col-12 col-xl-6 position-relative-xl">
                        <div id="camera-trap-questions" class="" data-interval="">
                            <div id="ct-item-container" class="ct-item-container">
                                <div id="ct-animals-present" class="ct-item active">
                                    <div class="row">
                                        <div class="col-sm-12">
                                            <div class="btn-toolbar gap-2">
                                                <div class="btn-group">
                                                    <input id="ct-search-input" type="text" class="form-control input-sm"
                                                           style="margin-bottom: 0; height: 34px;"
                                                           placeholder="${message(code: 'default.input.keywordSearch.placeholder', default: "Search by keyword")}">
                                                </div>
                                                <g:each var="cat" in="${wsParams?.categories}" status="i">
                                                    <div class="dropdown category-filter">
                                                        <button type="button" class="btn btn-outline-secondary dropdown-toggle" id="categoryDropdownMenu${i}" data-bs-toggle="dropdown" aria-haspopup="true" aria-expanded="false" data-idx="$i">${cat.name}</button>
                                                        <ul class="dropdown-menu" aria-labelledby="categoryDropdownMenu${i}">
                                                            <g:each var="entry" in="${cat.entries}" status="j">
                                                                <li>
                                                                    <a role="button" tabindex="-1" data-cat-idx="${i}" data-entry-idx="${j}" class="dropdown-item">
                                                                        <g:if test="${entry.hash}">
                                                                            <img src="${cl.imageUrlPrefix(type: 'wildlifespotter', name: "${entry.hash}.${entry.ext?:'png'}")}" height="100" width="100" title="${entry.name}" alt="${entry.name}"/>
                                                                        </g:if>
                                                                        <g:else>
                                                                            ${entry.name}
                                                                        </g:else>
                                                                    </a>
                                                                </li>
                                                            </g:each>
                                                        </ul>

                                                    </div>
                                                </g:each>
                                                <a role="button" tabindex="-1" class="btn btn-secondary" id="clear-filter">Clear filter</a>
                                            </div>
                                            <div id="ct-animals-no-filter" class="mt-3">
                                                <p>Researchers are interested in the animals listed below.  If you spot
                                                an animal not on this list - choose the most appropriate of the general
                                                groups below.</p>
                                            </div>
                                            <div id="ct-animals-filter" style="display: none;">
                                            </div>
                                            <p class="visually-hidden">Click 'i' for more information about each animal</p>
                                            %{--, or press the 'i' key on your keyboard--}%
                                        </div>
                                    </div>

                                    <div class="row">
                                        <div class="col-sm-12 ct-sub-item-container">
                                            <div class="ct-sub-item active sortable text-center" id="ct-animals-list" style="margin-bottom: 5rem;">
                                                <g:set var="animalInfos"
                                                       value="${wsParams.animals}"/>
                                                <g:render template="/transcribe/wildlifeSpotterWidget"
                                                          model="${[imageInfos: animalInfos, viewParams: viewParams]}"/>
                                            </div>
                                        </div>
                                    </div>

                                    <g:hiddenField name="skipNextAction" value="true"/>
                                </div>

                                <g:if test="${validator && transcribersAnswers && transcribersAnswers.size() > 0}">
                                    <div class="card my-3">
                                        <div class="card-header">
                                            <h3 class="card-title pt-2">Transcribers answers</h3>
                                        </div>
                                        <div class="card-body">

                                            <table class="table table-hover table-sm confirmation-table">
                                                <thead class="table-light">
                                                <tr class="fs-7 text-uppercase text-muted border-bottom align-content-start">
                                                    <th>Transcriber</th>
                                                    <th>Problem With Image</th>
                                                    <th>Animals Visible?</th>
                                                    <th>Selected Animal</th>
                                                    <th>Individual Count</th>
                                                    <th>Comment</th>
                                                </tr>
                                                </thead>
                                                <tbody id="tbody-answer-summary">
                                                    <g:each in="${transcribersAnswers}" var="answers" status="st">
                                                        <g:set var="answer" value="${answers}"/>
                                                        <g:set var="ans" value="${answer.get('fields')[0]}" />
                                                        <tr>
                                                            <th><cl:userDisplayName userId="${answer.get('fullyTranscribedBy')}"/></th>
                                                            <td>${ans.get('problemWithImage') ?: 'No'}</td>

                                                            %{--  No Animal in Photo  --}%
                                                            <g:if test="${ans.get('noAnimalsVisible') || ans.get('noAnimalsVisible') == 'yes'}">
                                                                <td>No</td>
                                                                <td colspan="3"></td>
                                                            </tr>
                                                            </g:if>

                                                            %{--  Animal in Photo  --}%
                                                            <g:elseif test="${ans.get('vernacularName') || ans.get('scientificName')}">

                                                                %{--  For each saved record  --}%
                                                                <g:each var="recordIdx" in="${ (0 ..(answer.get('fields').size() -1)) }" >
                                                                    <g:set var="selectedAnimalAns" value="${answer.get('fields')?.get(recordIdx)}" />
                                                                    <g:set var="selectedAnimalInfos"
                                                                           value="${[wsParams.animals.find{t -> return ((selectedAnimalAns?.get('vernacularName') && t.vernacularName == selectedAnimalAns?.get('vernacularName')) || (selectedAnimalAns?.get('scientificName') && t.scientificName == selectedAnimalAns?.get('scientificName')))}]}"/>

                                                                    %{--  Invalid Animal  --}%
                                                                    <g:if test="${selectedAnimalInfos?.size() > 0 && selectedAnimalInfos[0] == null}">
                                                                        <g:if test="${recordIdx > 0}">
                                                                            <tr>
                                                                                <td></td>
                                                                        </g:if>
                                                                        <td <g:if test="${recordIdx == 0}">colspan="2"</g:if>>
                                                                            <span style="color: red;">Invalid Transcription</span><br/>
                                                                            Animal option no longer in template
                                                                        </td>
                                                                        <td>
                                                                            <g:render template="/transcribe/wildlifeSpotterWidgetInvalid"
                                                                                      model="${[invalidVernacularName: selectedAnimalAns?.get('vernacularName')]}"/>
                                                                        </td>
                                                                        <td class="text-center">${selectedAnimalAns?.get('individualCount')}</td>
                                                                        <td>${selectedAnimalAns?.get('comment')}</td>
%{--                                                                        <g:if test="${recordIdx > 0}"></tr></g:if>--}%
                                                                    </g:if>
                                                                    %{--  Display Animal  --}%
                                                                    <g:else>
                                                                        <g:if test="${recordIdx == 0}">
                                                                            <td>Yes</td>
                                                                            <td>
                                                                                <g:render template="/transcribe/wildlifeSpotterWidget"
                                                                                          model="${[imageInfos: selectedAnimalInfos, isAnswers: true]}"/>
                                                                            </td>
                                                                            <td class="text-center">${selectedAnimalAns?.get('individualCount')}</td>
                                                                            <td>${selectedAnimalAns?.get('comment')}</td>
                                                                        </g:if>
                                                                        <g:else>
                                                                            <tr>
                                                                                <th colspan="3"></th>
                                                                                <td>
                                                                                    <g:render template="/transcribe/wildlifeSpotterWidget"
                                                                                              model="${[imageInfos: selectedAnimalInfos, isAnswers: true]}"/>
                                                                                </td>
                                                                                <td class="text-center">${selectedAnimalAns?.get('individualCount')}</td>
                                                                                <td>${selectedAnimalAns?.get('comment')}</td>
                                                                        </g:else>
                                                                    </g:else>

                                                                    </tr>
                                                                </g:each>

                                                            </g:elseif>


                                                    </g:each>
                                                </tbody>
                                            </table>

                                        </div>
                                    </div>
                                </g:if>


                                <div id="ws-dynamic-container" class="ct-item clearfix"></div>
                            </div>
                        </div>
                    </div>

            </div>

            <div id="ct-fields" style="display: none;"></div>
        </div>

        <script id="status-detail-list-template" type="text/x-mustache-template">
            <div class="list-group status_detail_list">
                <div class="list-group-item border-0 px-0 pt-0 pb-2 bg-transparent">
                    <div class="row g-2 fw-semibold">
                        <div class="col-sm-12 d-md-none">Species Selected</div>
                        <div class="col-md-8 col-xl-6 d-sm-none d-md-block">Species Name</div>
                    <g:if test="${AutoValidationType.fromString(viewParams.autoValidationType as String) == AutoValidationType.speciesWithCount}">
                        <div class="col-md-2 col-xl-3 text-md-center d-sm-none d-md-block">Animal Count</div>
                        <div class="col-md-2 col-xl-3 text-md-end d-sm-none d-md-block">Actions</div>
                    </g:if>
                    <g:if test="${AutoValidationType.fromString(viewParams.autoValidationType as String) == AutoValidationType.speciesOnly}">
                        <div class="col-md-4 text-md-end d-sm-none d-md-block">Actions</div>
                    </g:if>
                    </div>
                </div>
                {{#selectedAnimals}}
                <div class="list-group-item px-0 border-start-0 border-end-0 mt-1" data-item-index="{{index}}">
                    <div class="row g-2 align-items-start">
                        <div class="col-12 col-lg-8 col-md-6 col-xl-6 classificationRow">
                            <div class="animalName">{{name}}</div>
                            <div class="classificationComments">{{comment}}</div>
                            <g:if test="${AutoValidationType.fromString(viewParams.autoValidationType as String) == AutoValidationType.speciesOnly}">
                                <input type="hidden" name="numAnimals" data-validate-type="speciesOnly" data-default="{{curval}}" value="{{curval}}">
                            </g:if>
                        </div>
                        <g:if test="${AutoValidationType.fromString(viewParams.autoValidationType as String) == AutoValidationType.speciesWithCount}">
                        <div class="col-12 col-sm-6 col-md-2 col-xl-3">
                            <label for="numAnimals" class="form-label visually-hidden">Number of Animals</label>
                            <div class="input-group input-group-sm animalNum">
                                <button type="button" class="btn btn-outline-secondary animalCount animalCountMinus" title="Decrease count by 1" tabindex="-1">
                                    <i class="bi bi-dash-lg" aria-hidden="true"></i>
                                    <span class="visually-hidden">Decrease count by 1</span>
                                </button>
                                <input type="number"
                                       name="numAnimals"
                                       id="numAnimals"
                                       min="0" max="100"
                                       data-default="{{curval}}"
                                       data-validate-type="speciesWithCount"
                                       value="{{curval}}"
                                       class="form-control numAnimals text-center"
                                       tabindex="-1"/>
                                <button type="button" class="btn btn-outline-secondary animalCount animalCountPlus" title="Increase count by 1" tabindex="-1">
                                    <i class="bi bi-plus-lg" aria-hidden="true"></i>
                                    <span class="visually-hidden">Increase count by 1</span>
                                </button>
                            </div>
                        </div>
                        <div class="col-12 col-sm-6 col-md-2 col-xl-3 text-md-end">
                            <div class="btn-group btn-group-sm" role="group">
                                <button type="button"
                                        class="btn btn-light btn-sm border editCommentButton"
                                        title="Add a comment">
                                    <i class="bi bi-chat-dots-fill" tabindex="-1" aria-hidden="true"></i>
                                    <span class="visually-hidden">Add a comment</span>
                                </button>
                                <button type="button" class="btn btn-light border btn-sm animalDelete" title="Delete selection" tabindex="-1">
                                    <i aria-hidden="true" class="bi bi-x-lg"></i>
                                    <span class="visually-hidden">Delete selection</span>
                                </button>
                            </div>
                        </div>
                        </g:if>
                        <g:if test="${AutoValidationType.fromString(viewParams.autoValidationType as String) == AutoValidationType.speciesOnly}">
                        <div class="col-12 col-md-4 text-md-end">
                            <div class="btn-group btn-group-sm" role="group">
                                <button type="button"
                                        class="btn btn-light btn-sm border editCommentButton"
                                        title="Add a comment">
                                    <i class="bi bi-chat-dots-fill" tabindex="-1" aria-hidden="true"></i>
                                    <span class="visually-hidden">Add a comment</span>
                                </button>
                                <button type="button" class="btn btn-light border btn-sm animalDelete" title="Delete selection" tabindex="-1">
                                    <i aria-hidden="true" class="bi bi-x-lg"></i>
                                    <span class="visually-hidden">Delete selection</span>
                                </button>
                            </div>
                        </div>
                        </g:if>
                        <div class="col-12 editClassificationComments" style="display: none;">
                            <label for="{{index}}-comment" class="visually-hidden">Comment on the {{name}} you found</label>
                            <div class="d-flex gap-2 align-items-start mt-2">
                                <textarea id="{{index}}-comment" class="form-control p-1" rows="2">{{comment}}</textarea>
                                <button type="button" aria-expanded="false" class="btn btn-secondary saveCommentButton flex-shrink-0" tabindex="-1" style="display:none;">Save</button>
                            </div>
                        </div>
                    </div>
                </div>
                {{/selectedAnimals}}
            </div>
        </script>

        <script id="input-template" type="text/x-mustache-template">
            <input id="{{id}}" name="{{id}}" type="hidden" value="{{value}}" />
        </script>

        <script id="detail-template" type="text/x-mustache-template">
            <div class="detail-animal mx-auto d-flex flex-column align-items-center">
                <div class="detail-animal-carousel">
                    <div id="ct-full-image-carousel" data-bs-interval="false" class="carousel slide" data-item-index="{{itemIndex}}">
                        <span class="ws-selector ws-selected ws-selected-large {{animal.selected}}"
                              data-container="body"
                              aria-selected="{{animal.isSelected}}"
                              data-validation-type="${viewParams.autoValidationType}"
                              title="${g.message(code: 'wildlifespotter.widget.badge.title', args: ['{{animal.vernacularName}}'])}">
                            <i class="bi bi-check-lg" aria-hidden="true"></i>
                        </span>
                        <span class="ws-full-image-carousel-close">&times;</span>
                        <div class="carousel-indicators">
                            {{#animal.images}}
                            <button type="button" data-bs-target="#ct-full-image-carousel" class="{{active}}" aria-current="{{ariaCurrent}}" data-bs-slide-to="{{idx}}" aria-label="Slide {{idxLabel}}"></button>
                            {{/animal.images}}
                        </div>
                        <div class="carousel-inner" data-container="body">
                            {{#animal.images}}
                            <div class="carousel-item {{active}}">
                                <cl:sizedImage class="d-block w-100" prefix="wildlifespotter" name="{{hash}}" width="804" height="550" format="jpg" alt="{{animal.vernacularName}}" template="true"/>
                            </div>
                            {{/animal.images}}
                            %{--  display placeholder if animal.images is empty --}%
                            {{^animal.images}}
                            <div class="carousel-item active">
                                <cl:wsPlaceholderImage class="d-block w-100" width="804" height="550" alt="{{animal.vernacularName}}"/>
                            </div>
                            {{/animal.images}}
                        </div>
                        <button class="carousel-control-prev" type="button" data-bs-target="#ct-full-image-carousel" data-bs-slide="prev">
                            <span class="carousel-control-prev-icon" aria-hidden="true"></span>
                            <span class="visually-hidden">Previous</span>
                        </button>
                        <button class="carousel-control-next" type="button" data-bs-target="#ct-full-image-carousel" data-bs-slide="next">
                            <span class="carousel-control-next-icon" aria-hidden="true"></span>
                            <span class="visually-hidden">Next</span>
                        </button>
                    </div>
                </div>
                <div class="description mt-3">
                    <div class="card mb-2">
                        <div class="card-header">
                            <h4 class="title">{{animal.vernacularName}}{{#animal.scientificName}} <span class="scientific-name">({{animal.scientificName}})</span>{{/animal.scientificName}}</h4>
                        </div>
                        <div class="card-body">
                            <h4 class="features"><g:message code="wildlifespotter.detail.features" default="Distinguishing features"/></h4>
                            <div class="featurestext">{{{animal.description}}}</div>
                        </div>
                    </div>
                </div>
            </div>
        </script>

        <script id="filter-summary" type="text/x-mustache-template">
            <div class="filterInfo">
                <ul class="filterInfo show">
                    {{#categories}}
                    <li><strong>{{name}}:</strong><span>{{value}}</span></li>
                    {{/categories}}
                </ul>
            </div>
        </script>

        <asset:javascript src="transcribe/wildlifespotter.js" asset-defer=""/>
        <asset:script type="text/javascript">
            var imgPrefix = "<cl:imageUrlPrefix type="wildlifespotter" />";
            var wsParams = <cl:json value="${wsParams}"/>;
            var recordValues = <cl:json value="${recordValues}"/>;
            var placeholders = <cl:json value="${placeholders}"/>;
            wildlifespotter(wsParams, imgPrefix, recordValues, placeholders);
        </asset:script>
    </content>
</g:applyLayout>