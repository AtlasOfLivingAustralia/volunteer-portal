<%@ page import="au.org.ala.volunteer.Template" %>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="${grailsApplication.config.getProperty('ala.skin', String)}"/>
    <g:set var="templateEntityName" value="${message(code: 'template.label', default: 'Template')}"/>
    <title><g:message code="wildlifeSpotter.template.label" default="Audio Template Configuration"/></title>
    <asset:stylesheet href="inline-player.css" />
    <style>
    .pointer {
        cursor: pointer;
    }

    </style>
</head>

<body class="admin">
<cl:headerContent title="${message(code: 'default.wildlifeSpotterOptions.label', default: 'Audio Transcribe Options')}"
                  selectedNavItem="bvpadmin">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'admin'), label: message(code: 'default.admin.label', default: 'Administration')],
                [link: createLink(controller: 'template', action: 'list'), label: message(code: 'template.manage.label', default: "Manage Templates")],
                [link: createLink(controller: 'template', action: 'edit', id: templateInstance.id), label: "${message(code: 'default.edit.label', args: [templateEntityName])} - ${templateInstance.name}"]
        ]
    %>

    <h2>Template: ${templateInstance.name}</h2>
</cl:headerContent>

<div class="container" ng-app="wildlifespottertemplateconfig" ng-controller="TemplateConfigController as tcc">
    <div class="row">
        <div class="col-sm-12">
            <button class="btn btn-primary mt-3 mb-2 float-end" ng-click="tcc.save()">Save Configuration</button>
        </div>
    </div>

    <div class="row">
        <div class="col-sm-12">
            <div class="card mt-2">
                <div class="card-body">
                    <div class="float-end">
                        <button class="btn btn-sm btn-outline-secondary" ng-click="tcc.addCategory()" title="Add category" aria-label="Add category">
                            <i class="bi bi-plus-lg" aria-hidden="true"></i>
                        </button>
                        <button class="btn btn-sm btn-outline-secondary" ng-click="tcc.minimizeAll(tcc.categoryUiStatus)"
                                title="Minimize all" aria-label="Minimize all">
                            <i class="bi bi-dash-lg" aria-hidden="true"></i>
                        </button>
                        <button class="btn btn-sm btn-outline-secondary" ngf-select="tcc.uploadCategoryJSON($file)"
                                title="Upload Categories as JSON" aria-label="Upload Categories as JSON">
                            <i class="bi bi-upload" aria-hidden="true"></i>
                        </button>
                        <button class="btn btn-sm btn-outline-secondary" ng-click="tcc.downloadCategoryJSON()"
                                title="Download Categories as JSON" aria-label="Download Categories as JSON">
                            <i class="bi bi-download" aria-hidden="true"></i>
                        </button>
                    </div>
                    <div class="col-sm">
                        <h3>
                            Categories
                        </h3>
                    </div>
                    <div class="border-bottom border-secondary-subtle border-2 my-3"></div>

                    <div class="card mt-2" ng-repeat="c in tcc.model.categories">
                        <div class="card-header pointer"
                             ng-click="tcc.categoryUiStatus[$index].minimized = !tcc.categoryUiStatus[$index].minimized">
                            <div class="float-end">
                                <div class="btn-group btn-group-sm" role="group" aria-label="Category options">
                                    <button class="btn btn-sm btn-outline-secondary" title="Move category up"
                                            ng-click="tcc.moveCategoryUp($index); $event.stopPropagation();" aria-label="Move category up">
                                        <i class="bi bi-arrow-up" aria-hidden="true"></i>
                                    </button>
                                    <button class="btn btn-sm btn-outline-secondary" title="Move category down"
                                            ng-click="tcc.moveCategoryDown($index); $event.stopPropagation();" aria-label="Move category down">
                                        <i class="bi bi-arrow-down" aria-hidden="true"></i>
                                    </button>
                                    <button ng-if="!tcc.categoryUiStatus[$index].minimized" class="btn btn-sm btn-outline-secondary" title="Minimize category"
                                            ng-click="tcc.categoryUiStatus[$index].minimized = true; $event.stopPropagation();" aria-label="Minimize category">
                                        <i class="bi bi-dash-lg" aria-hidden="true"></i>
                                    </button>
                                    <button ng-if="tcc.categoryUiStatus[$index].minimized" class="btn btn-sm btn-outline-secondary" title="Maximize category"
                                            ng-click="tcc.categoryUiStatus[$index].minimized = false; $event.stopPropagation();" aria-label="Maximize category">
                                        <i class="bi bi-window" aria-hidden="true"></i>
                                    </button>
                                </div>
                                <button class="btn  btn-sm btn-outline-danger btn-sm" title="Remove category"
                                        ng-click="tcc.removeCategory($index); $event.stopPropagation();" aria-label="Remove category">
                                    <i class="bi bi-x-lg" aria-hidden="true"></i>
                                </button>
                            </div>

                            <h4 class="card-title" ng-bind="c.name || 'New category'"></h4>
                        </div>

                        <div class="minimizable" ng-show="!tcc.categoryUiStatus[$index].minimized">
                            <div class="card-body">
                                <form>
                                    <div class="form-group">
                                        <label>Name</label>
                                        <input type="text" class="form-control" placeholder="Category name" ng-model="c.name"
                                               ng-change="tcc.categoryChange(c)">
                                    </div>
                                </form>
                            </div>
                            <table class="table mb-0">
                                <thead>
                                <tr>
                                    <th class="col-sm-8 col-xl-9">Entry Name</th>
                                    <th>Icon</th>
                                    <th class="text-end">
                                        <button class="btn btn-sm btn-secondary" title="Add entry"
                                                ng-click="tcc.addEntry(c)" aria-label="Add entry">
                                            <i class="bi bi-plus-lg" aria-hidden="true"></i>
                                        </button>
                                        <button class="btn btn-sm btn-secondary" title="Upload multiple category images"
                                                type="button"
                                                ngf-drop="tcc.addManyImages(null,c,$files)"
                                                ngf-select="tcc.addManyImages(null,c,$files)"
                                                ngf-accept="'image/*'"
                                                title="upload multiple category images" aria-label="Upload multiple category images"><i
                                                class="bi bi-upload" aria-hidden="true"></i></button>
                                    </th>
                                </tr>
                                </thead>
                                <tbody>
                                <tr ng-repeat="e in c.entries">
                                    <td class="align-top">
                                        <input type="text" class="form-control" placeholder="Entry name" ng-model="e.name"
                                               ng-change="tcc.entryChange(c, e)">
                                    </td>
                                    <td ngf-drop="tcc.addImage(c.entries,$index,$files)" ngf-accept="'image/*'">
                                        <img ng-class="{'img-thumbnail': tcc.entryUrl(e)}" ng-if="tcc.entryUrl(e) !== ''" ng-src="{{tcc.entryUrl(e)}}">
                                        <img class="img-thumbnail" ng-if="tcc.entryUrl(e) === ''" src="https://via.placeholder.com/80?text=No+image">
                                    </td>
                                    <td class="align-top">
                                        <button class="btn btn-sm btn-outline-secondary" type="button" title="Upload entry image"
                                                ngf-select="tcc.addImage(c.entries,$index,$files)" ngf-accept="'image/*'" aria-label="Upload entry image">
                                            <i class="bi bi-upload" aria-hidden="true"></i>
                                        </button>
                                        <button class="btn btn-sm btn-outline-secondary" ng-click="tcc.moveUp(c.entries,$index)" title="Move entry up" aria-label="Move entry up">
                                            <i class="bi bi-arrow-up" aria-hidden="true"></i>
                                        </button>
                                        <button class="btn btn-sm btn-outline-secondary" ng-click="tcc.moveDown(c.entries,$index)" title="Move entry down" aria-label="Move entry down">
                                            <i class="bi bi-arrow-down" aria-hidden="true"></i>
                                        </button>
                                        <button class="btn btn-sm btn-danger" ng-click="tcc.removeEntry(c,$index)" title="Remove entry" aria-label="Remove entry">
                                            <i class="bi bi-x-lg" aria-hidden="true"></i>
                                        </button>
                                    </td>
                                </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                    <button class="btn btn-sm btn-secondary" ng-click="tcc.addCategory()">
                        <i class="bi bi-plus-lg" aria-hidden="true"></i> Add category
                    </button>
                </div>
            </div>
        </div>
    </div>

    <div class="row">
        <div class="col-sm-12">
            <div class="card mt-3">
                <div class="card-body">
                    <div class="float-end">
                        <button class="btn btn-sm btn-outline-secondary" ng-click="tcc.addAnimal()" aria-label="Add animal"><i class="bi bi-plus-lg" aria-hidden="true"></i></button>
                        <button class="btn btn-sm btn-outline-secondary" ng-click="tcc.sortAnimals()" title="Sort alphabetically" aria-label="Sort alphabetically"><i
                                class="bi bi-sort-alpha-down" aria-hidden="true"></i></button>
                        <button class="btn btn-sm btn-outline-secondary" ng-click="tcc.minimizeAll(tcc.animalUiStatus)"
                                title="Minimize all" aria-label="Minimize all"><i class="bi bi-dash-lg" aria-hidden="true"></i></button>
                        <button class="btn btn-sm btn-outline-secondary" ngf-select="tcc.uploadAnimalCSV($file)"
                                title="Upload CSV of animals" aria-label="Upload CSV of animals"><i class="bi bi-upload" aria-hidden="true"></i></button>
                        <button class="btn btn-sm btn-outline-secondary" ng-click="tcc.downloadAnimalCSV()"
                                title="Download CSV of animals" aria-label="Download CSV of animals"><i class="bi bi-download" aria-hidden="true"></i></button>
                    </div>
                    <div class="col-sm">
                        <h3>
                            Animals
                        </h3>
                    </div>
                    <div class="border-bottom border-secondary-subtle border-2 my-3"></div>

                    <div class="card mt-2" ng-repeat="a in tcc.model.animals" data-animal-card>
                <div class="card-header pointer"
                     ng-click="tcc.animalUiStatus[$index].minimized = !tcc.animalUiStatus[$index].minimized">
                    <div class="float-end">
                        <div class="btn-group btn-group-sm" role="group" aria-label="Animal options">
                            <button class="btn btn-sm btn-outline-secondary" title="Move animal up"
                                    ng-click="tcc.moveAnimalUp($index); $event.stopPropagation();" aria-label="Move animal up">
                                <i class="bi bi-arrow-up" aria-hidden="true"></i>
                            </button>
                            <button class="btn btn-sm btn-outline-secondary" title="Move animal down"
                                    ng-click="tcc.moveAnimalDown($index); $event.stopPropagation();" aria-label="Move animal down">
                                <i class="bi bi-arrow-down" aria-hidden="true"></i>
                            </button>
                            <button ng-if="!tcc.animalUiStatus[$index].minimized" class="btn btn-sm btn-outline-secondary"
                                    title="Minimize animal"
                                    ng-click="tcc.animalUiStatus[$index].minimized = true; $event.stopPropagation();" aria-label="Minimize animal">
                                <i class="bi bi-dash-lg" aria-hidden="true"></i>
                            </button>
                            <button ng-if="tcc.animalUiStatus[$index].minimized" class="btn btn-sm btn-outline-secondary"
                                    title="Maximize animal"
                                    ng-click="tcc.animalUiStatus[$index].minimized = false; $event.stopPropagation();" aria-label="Maximize animal">
                                <i class="bi bi-window" aria-hidden="true"></i>
                            </button>
                        </div>
                        <button class="btn btn-sm btn-outline-danger btn-sm" title="Remove animal"
                                ng-click="tcc.removeAnimal($index); $event.stopPropagation()" aria-label="Remove animal"><i
                                class="bi bi-x-lg" aria-hidden="true"></i></button>
                    </div>

                    <h4 class="card-title" ng-bind="tcc.fullName(a) || 'New animal'"></h4>
                </div>

                <div class="minimizable" ng-show="!tcc.animalUiStatus[$index].minimized">
                    <div class="card-body">
                        <form>
                            <div class="form-group">
                                <label>Common Name</label>
                                <input type="text" class="form-control" placeholder="Animal name"
                                       ng-model="a.vernacularName">
                            </div>

                            <div class="form-group">
                                <label>Scientific Name</label>
                                <input type="text" class="form-control" placeholder="Animal name"
                                       ng-model="a.scientificName">
                            </div>

                            <div class="form-group">
                                <label>Description</label>
                                <textarea class="form-control" placeholder="Description (markdown?)" rows="3"
                                          ng-model="a.description"></textarea>
                            </div>

                            <div class="form-group" ng-repeat="c in tcc.model.categories">
                                <label>{{c.name}}</label>
                                <select class="form-select" ng-options="e.name as e.name for e in c.entries"
                                        ng-model="a.categories[c.name]">
                                    <option value="">Other</option>
                                </select>
                            </div>
                        </form>
                    </div>
                    <table class="table">
                        <thead>
                        <tr>
                            <th style="padding-left: 15px;">Image</th>
                            <th class="text-end">
                                <button class="btn btn-sm btn-secondary" ng-click="tcc.addBlankImage(a)"
                                        ng-disabled="a.images.length > 0" title="Add blank image for this animal">
                                    <i class="bi bi-plus-lg" aria-hidden="true"></i>
                                </button>
                                <button class="btn btn-sm btn-secondary"
                                        type="button"
                                        ngf-select="tcc.addManyImages(a,null,$files)"
                                        ngf-multiple="false"
                                        ngf-accept="'image/*'"
                                        ng-disabled="a.images.length > 0"
                                        title="Upload multiple images for this animal">
                                    <i class="bi bi-upload" aria-hidden="true"></i>
                                </button>
                            </th>
                        </tr>
                        </thead>
                        <tbody>
                        <tr ng-repeat="i in a.images">
                            <td style="padding-left: 15px;" ngf-drop="tcc.addImage(a.images,$index,$files)">
                                <img class="img-thumbnail" ng-if="tcc.imageUrl(i) !== ''" ng-src="{{tcc.imageUrl(i)}}">
                                <img class="img-thumbnail" ng-if="tcc.imageUrl(i) === ''" src="https://via.placeholder.com/150?text=No+image">
                            </td>
                            <td class="align-top">
                                <button class="btn btn-sm btn-secondary" type="button" title="Upload image"
                                        ngf-select="tcc.addImage(a.images,$index,$files)" ngf-accept="'image/*'" aria-label="Upload image"><i
                                        class="bi bi-upload" aria-hidden="true"></i></button>
                                <button class="btn btn-sm btn-outline-danger" title="Remove image" ng-click="tcc.removeImage(a,$index)" aria-label="Remove image"><i
                                        class="bi bi-x-lg" aria-hidden="true"></i></button>
                            </td>
                        </tr>
                        </tbody>
                    </table>
                    <table class="table mb-0">
                        <thead>
                        <tr>
                            <th style="padding-left: 15px;">Audio Samples</th>
                            <th class="text-end">
                                <button class="btn btn-sm btn-secondary"
                                        type="button"
                                        ngf-select="tcc.addManyAudio(a,null,$files)"
                                        ngf-multiple="true"
                                        ngf-accept="'audio/*'"
                                        title="Upload multiple audio samples for this animal" aria-label="Upload multiple audio samples for this animal">
                                    <i class="bi bi-upload" aria-hidden="true"></i>
                                </button>
                            </th>
                        </tr>
                        </thead>
                        <tbody>
                        <tr ng-repeat="i in a.audio">
                            <td class="audio-flat"  style="padding-left: 15px;" ngf-drop="tcc.addAudio(a.audio,$index,$files)">
                                <span class="sm2_link"><a href="{{tcc.audioUrl(i)}}">Audio Sample {{$index + 1}}</a></span> <span ng-if="$index == 0">(This sample will be displayed on the animal selection view)</span>
                            </td>
                            <td>
                                <button class="btn btn-sm btn-outline-secondary" type="button" title="Upload audio sample"
                                        ngf-select="tcc.addAudio(a.audio,$index,$files)" ngf-accept="'audio/*'" aria-label="Upload audio sample"><i
                                        class="bi bi-upload" aria-hidden="true"></i></button>
                                <button class="btn btn-sm btn-outline-danger" ng-click="tcc.removeAudio(a,$index)" aria-label="Remove audio"><i
                                        class="bi bi-x-lg" aria-hidden="true"></i></button>
                            </td>
                        </tr>
                        </tbody>
                    </table>
                </div>
            </div>
                    <button class="btn btn-sm btn-secondary" ng-click="tcc.addAnimal()"><i class="bi bi-plus-lg" aria-hidden="true"></i> Add animal</button>
                    <button class="btn btn-sm btn-outline-secondary float-end" ng-click="tcc.scrollToTop()"><i class="bi bi-arrow-up" aria-hidden="true"></i> Return to top</button>
                </div>
            </div>
        </div>
    </div>

    <div class="row">
        <div class="col-sm-12">
            <button class="btn btn-primary float-end mt-3 mb-2" ng-click="tcc.save()">Save Configuration</button>
        </div>
    </div>
</div>
<asset:script type="text/javascript">
    var T_CONF = {
        templateId:${templateInstance.id},
        viewParams:<cl:json value="${viewParams2}"/>,
        submitUrl: "<g:createLink controller="template" action="uploadSpotterFile"/>",
        audioSubmitUrl: "<g:createLink controller="template" action="uploadSpotterFile" params="[fileType: 'audio']"/>",
        imageUrlTemplate: "<cl:sizedImageUrl prefix="wildlifespotter" name="{{name}}" width="{{width}}" height="{{height}}" format="{{format}}" template="true"/>",
        audioUrlTemplate: "<cl:audioUrl prefix="audiotranscribe" name="{{name}}" format="{{format}}" template="true"/>",
        saveTemplateUrl: "<g:createLink controller="template" action="saveWildlifeTemplateConfig" id="${id}"/>"
    };
</asset:script>

<asset:javascript src="audio-template-config.js" asset-defer=""/>
<asset:javascript src="template-config.js" asset-defer=""/>

</body>
</html>
