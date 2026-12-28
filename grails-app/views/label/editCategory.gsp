<%@ page import="au.org.ala.volunteer.User" %>
<%@ page import="au.org.ala.volunteer.DateConstants" %>
<%@ page import="au.org.ala.volunteer.LabelColour" %>
<!DOCTYPE html>
<html>
<head>
    <meta name="layout" content="digivol-admin">
    <meta name="admin-nav" content="tags">
    <g:set var="entityName" value="${message(code: 'default.label.label', default: 'Tag')}"/>
    <g:set var="entityNamePlural" value="${message(code: 'default.label.plural.label', default: 'Tags')}"/>
    <title><cl:pageTitle title="${message(code: 'label.admin.editCategory.label', default: 'Edit Category')}"/></title>
    <style>
        .save-label-button, .cancel-label-button {
            display: none;
        }

        .edit-label-button, .delete-label-button {
            display: inline;
        }

        .focus {
            outline: -webkit-focus-ring-color auto 1px;
        }

    </style>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'label.admin.editCategory.label', default: 'Edit Category')}" hideTitle="true">
    <%
        pageScope.crumbs = [
                [link: createLink(controller: 'label'), label: message(code: 'default.label.admin', default: 'Manage Tags')]
        ]
    %>
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'label.admin.editCategory.label', default: 'Edit Category')}</h1>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
        </div>
    </div>
</cl:adminHeaderContent>

<g:set var="isProtected" value="${(loadedDefaultLabels && labelCategory.isDefault)}"/>

<div>
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Edit the category details and manage its tags below.</p>
                <p class="mb-0">* denotes required information.</p>
            </div>
        </div>
    </div>

    <g:form controller="label" action="updateCategory" method="POST">
        <section class="card shadow-sm">
            <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">${message(code: 'default.label.category.label', default: 'Category')} details</h2>
            <div class="card-body">
                <g:if test="${isProtected}">
                    <blockquote class="text-muted small quote mb-3">
                        <i class="bi bi-info-lg me-2" aria-hidden="true"></i>This category is a default, system-loaded category. It and default tags are not editable. You may add to the existing tags, however.
                    </blockquote>
                </g:if>
                <div class="mb-3">
                    <label class="form-label fw-semibold" for="name">Category Name<web:requiredStar/></label>
                    <input class="form-control" id="name" name="name" type="text"
                           placeholder="Example category"
                           value="${labelCategory.name}"
                           ${(isProtected ? "disabled='disabled'" : '')} required="required"/>
                    <input type="hidden" name="categoryId" value="${labelCategory.id}"/>
                </div>
                <div class="mb-3">
                    <label class="form-label fw-semibold" for="label-colour">Tag Colour<web:requiredStar/></label>
                    <g:select name="labelColour" id="label-colour"
                              class="form-select mb-3"
                              from="${LabelColour.values()}"
                              keys="${LabelColour.values()*.name()}"
                              required="required"
                              noSelection="['':'- Select a Tag Colour -']"
                              value="${labelCategory?.labelColour}"/>
                    <div class="mb-3" id="example-tag-display">
                        <g:set var="labelColourClass" value="${(!labelCategory.labelColour ? 'base' : labelCategory.labelColour)}"/>
                        <web:badge badge="${labelColourClass}" id="example-tag">Example Tag</web:badge>
                    </div>
                </div>
            </div>
        </section>
        <div class="d-flex align-items-center gap-3 mt-4">
            <input type="submit" class="save btn btn-primary px-4" id="addButton"
                   value="${message(code: 'default.button.add.label', default: 'Save Category')}"/>
        </div>
    </g:form>

    <section class="card shadow-sm mt-4 mb-4">
        <h2 class="card-header bg-body-tertiary fs-6 fw-semibold mb-0">${entityNamePlural} for ${labelCategory.name}</h2>
        <div class="card-body">
            <g:form controller="label" action="saveNewLabel" method="POST">
                <div class="mb-3">
                    <label class="form-label fw-semibold" for="value">Add ${entityName}<web:requiredStar/></label>
                    <input type="hidden" name="categoryId" value="${labelCategory.id}"/>
                    <div class="input-group">
                        <input class="form-control" id="value" name="value" type="text"
                               placeholder="Example ${entityName}"
                               required="required"/>
                        <input type="submit" class="save btn btn-secondary" id="addLabelButton"
                               value="${message(code: 'default.button.add.label', default: 'Add Tag')}"/>
                    </div>
                </div>
            </g:form>

            <div class="row">
                <div class="col-12">
                    <cl:searchBox id="searchBox" searchWhat="${entityNamePlural}" placeholder="Search ${entityNamePlural}..."/>
                    <web:badge class="small bg-secondary mt-2 mb-2">${labelCategory.labels?.size() ?: 0} ${entityNamePlural}</web:badge>
                </div>
            </div>

            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top" id="label-list">
                        <thead class="table-light">
                            <tr class="fs-7 text-uppercase text-muted border-bottom">
                                <th>Tag Name</th>
                                <th>Last Updated</th>
                                <th>Created By</th>
                                <th><span class="visually-hidden">Actions</span></th>
                            </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${labelCategory.labels.sort { a, b -> a.value <=> b.value }}" status="i" var="label">
                            <tr class="label-data">
                                <td style="vertical-align: middle;" class="label-value col-md-6" data-label-id="${label.id}">
                                    ${label.value}
                                </td>
                                <td style="vertical-align: middle;" class="col-md-2">
                                    ${formatDate(date: label.updatedDate, format: DateConstants.DATE_TIME_FORMAT)}
                                </td>
                                <td style="vertical-align: middle;" class="col-md-2">
                                    ${User.get(label.createdBy)?.displayName ?: 'System'}
                                </td>
                                <td class="col-md-2 text-end">
                                    <div class="btn-group btn-group-sm" role="group" aria-label="Label Actions">
                                        <button type="button" class="btn btn-sm btn-light border view-tags-button"
                                                data-label-name="${label.value}"
                                                data-label-id="${label.id}"
                                                title="${message(code: 'label.viewtags.label', default: 'View Tag Usage')}" aria-label="${message(code: 'label.viewtags.label', default: 'View Tag Usage')}">
                                            <i class="bi bi-tags-fill" aria-hidden="true"></i>
                                        </button>

                                        <g:set var="isEditable" value="${(!isProtected || (isProtected && !label.isDefault))}"/>
                                        <g:if test="${(isEditable)}">
                                            <button type="button" class="btn btn-sm btn-light border change-cat-button"
                                                    data-label-name="${label.value}"
                                                    data-label-id="${label.id}"
                                                    title="${message(code: 'label.changecat.label', default: 'Move to a different Category')}" aria-label="${message(code: 'label.changecat.label', default: 'Move to a different Category')}">
                                                <i class="bi bi-box-arrow-up-right" aria-hidden="true"></i>
                                            </button>

                                            <button type="button" class="btn btn-sm btn-light border edit-label-button"
                                                    title="${message(code: 'default.button.edit.label', default: 'Edit')}" aria-label="${message(code: 'default.button.edit.label', default: 'Edit')}">
                                                <i class="bi bi-pencil-fill" aria-hidden="true"></i>
                                            </button>

                                            <button type="button" class="btn btn-sm btn-light border save-label-button"
                                                    title="${message(code: 'default.button.add.label', default: 'Save')}" aria-label="${message(code: 'default.button.add.label', default: 'Save')}">
                                                <i class="bi bi-floppy-fill" aria-hidden="true"></i>
                                            </button>

                                            <button type="button" class="btn btn-sm btn-light border cancel-label-button"
                                                    title="${message(code: 'default.button.cancel.label', default: 'Cancel')}" aria-label="${message(code: 'default.button.cancel.label', default: 'Cancel')}">
                                                <i class="bi bi-slash-circle" aria-hidden="true"></i>
                                            </button>

                                            <button type="button" class="btn btn-sm btn-danger delete-label-button"
                                                    data-href="${createLink(controller: 'label', action: 'deleteLabel', id: label.id)}"
                                                    title="${message(code: 'default.button.delete.label', default: 'Delete')}" aria-label="${message(code: 'default.button.delete.label', default: 'Delete')}">
                                                <i class="bi bi-x-lg" aria-hidden="true"></i>
                                            </button>
                                        </g:if>
                                    </div>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>
                </div>
            </div>

        </div>
    </section>
    <div class="row">
        <div class="col-12 mb-3">
            <cl:returnToTopButton/>
        </div>
    </div>
</div>

<!-- View Tags Modal -->
<div class="modal fade" id="view-labels-modal" tabindex="-1" role="dialog" aria-labelledby="myModalLabel">
    <div class="modal-dialog modal-lg" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h4>${message(code: 'default.label.label', default: 'Tag')} Usage for: '<span id="view-label-name"></span>'</h4>
            </div>
            <div class="modal-body">
                <div class="overflow-auto" style="max-height: 350px;">
                    <div id="view-label-list"></div>
                </div>
            </div>
            <div class="modal-footer">
                <button class="btn btn-secondary" id="btn-close-view-labels">OK</button>
            </div>
        </div>
    </div>
</div>

<!-- Change Category Modal -->
<div class="modal fade" id="change-cat-modal" tabindex="-1" role="dialog" aria-labelledby="myModalLabel">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h4>Change ${message(code: 'default.label.label', default: 'Tag')} Category: '<span id="change-cat-label-name"></span>'</h4>
            </div>
            <div class="modal-body">
                <div class="row">
                    <p>Select the new category for this ${message(code: 'default.label.label', default: 'Tag')}.</p>
                    <div class="col-md-12" style="margin-left: 5px;">
                        <div class="form-group">
                            <label class="form-label fw-semibold col-md-4" for="newCategory">
                                New Category:
                            </label>
                            <div class="col-md-8" style="vertical-align: middle;">
                                <g:set var="categoryFilterList" value="${categoryList.findAll{it.id != labelCategory.id}}"/>
                                <g:select name="newCategory"
                                          class="form-select"
                                          from="${categoryFilterList}"
                                          optionKey="id"
                                          optionValue="name"
                                          noSelection="[0:'- Select a new Category -']"/>
                                <input type="hidden" name="changeCatLabelId" id="cat-change-label-id" value=""/>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button class="btn btn-outline-secondary" id="btn-close-change-cat">Cancel</button>
                <button class="btn btn-primary" id="btn-save-change-cat">Save</button>
            </div>
        </div>
    </div>
</div>

<asset:script type="text/javascript">
$(function($) {
    var activeRow = null;
    var valueBackup = "";

    $.extend({
        postGo: function(url, params) {
            var $form = $("<form>")
                .attr("method", "post")
                .attr("action", url);
            $.each(params, function(name, value) {
                $("<input type='hidden'>")
                    .attr("name", name)
                    .attr("value", value)
                    .appendTo($form);
            });
            $form.appendTo("body");
            $form.submit();
        }
    });

    /**
    * Updates the data attr with new label name. Assumes ele is the row/parent element and searches for the
    * buttons as children.
    * @param ele the parent element
    * @param newLabelName the new label name.
    */
    function updateLabel(ele, newLabelName) {
        var changeCatButton = $(ele).find('.change-cat-button');
        if (changeCatButton.length > 0) {
            $(changeCatButton).attr('data-label-name', newLabelName);
        }

        var viewTagsButton = $(ele).find('.view-tags-button');
        if (viewTagsButton.length > 0) {
            $(viewTagsButton).attr('data-label-name', newLabelName);
        }
    }

    $(".change-cat-button").click(function() {
        var labelName = $(this).data('label-name');
        var labelId = $(this).data('label-id');
        //console.log("LabelID: " + labelId);
        $('#change-cat-label-name').text(labelName);
        $('#cat-change-label-id').val(labelId);
        //console.log("Setting hidden field to " + $('#cat-change-label-id').val());
        //$( "#change-cat-modal" ).modal( "show" );
        bootstrap.Modal.getOrCreateInstance(document.getElementById('change-cat-modal')).show();
    });

    $("#btn-close-change-cat").click(function() {
        //$( "#change-cat-modal" ).modal( "hide" );
        bootstrap.Modal.getOrCreateInstance(document.getElementById('change-cat-modal')).hide();
    });

    $("#btn-save-change-cat").click(function() {
        // Save change category.
        //console.log("saving category change");
        var labelId = $('#cat-change-label-id').val();
        var newCategory = $('#newCategory').val();
        //console.log("Label ID: " + labelId + ", newCategory: " + newCategory);
        if (labelId !== undefined && newCategory !== undefined) {
            var href = "${createLink(controller: 'label', action: 'changeCategory')}?labelId=" + labelId + "&newCategory=" + newCategory;
            $.postGo(href);
        }
    });

    $(".view-tags-button").click(function(e) {
        e.preventDefault();
        var labelName = $(this).data('label-name');
        var labelId = $(this).data('label-id');
        var href = "${createLink(controller: 'label', action: 'labelUsage')}?id=" + labelId;
        $('#view-label-name').html(labelName);
        $('#view-label-list').html("<i class='bi bi-arrow-repeat icon-pulse icon-3x icon-fw' aria-hidden='true'></i><span class='visually-hidden'>Loading...</span>");

        $.get(href, function(data) {
            var $div = $('<div>');
            if (data.projects !== undefined && data.projects.length > 0) {
                $div.append('<h4>Projects ('+ data.projects.length +'):</h4>');
                var $ul = $('<ul class="list-group list-group-flush">');
                $.each(data.projects, function(index, project) {
                    if (index > 100) {
                        var $li = $('<li class="list-group-item" style="font-size: 0.9em;">').text((data.projects.length - index) + ' more.');
                        $ul.append($li);
                        return false;
                    }
                    var $li = $('<li class="list-group-item" style="font-size: 0.9em;">').text(project.name);
                    $ul.append($li);
                });
                $div.append($ul);
            }

            if (data.landingPages !== undefined && data.landingPages.length > 0) {
                $div.append('<h4>Landing Pages ('+ data.landingPages.length +'):</h4>');
                var $ul = $('<ul class="list-group list-group-flush">');
                $.each(data.landingPages, function(index, page) {
                    var $li = $('<li class="list-group-item" style="font-size: 0.9em;">').text(page.name);
                    $ul.append($li);
                });
                $div.append($ul);
            }

            $('#view-label-list').html($div);
        }).fail(function(jqXHR, textStatus) {
            $('#view-label-list').html("No entities found.");
            //console.log(jqXHR);
        });

        //$( "#view-labels-modal" ).modal( "show" );
        bootstrap.Modal.getOrCreateInstance(document.getElementById('view-labels-modal')).show();
    });

    $("#btn-close-view-labels").click(function(e) {
        e.preventDefault();
        //$( "#view-labels-modal" ).modal( "hide" );
        bootstrap.Modal.getOrCreateInstance(document.getElementById('view-labels-modal')).hide();
    });

    // Attach click event listeners to each row
    /**
     * Toggles the editable nature of the tag value.
     * @param ele the element where the event originated (e.g. button).
     */
    function toggleEdit(ele) {
        var $row = $(ele).closest('tr.label-data');

        if (activeRow !== null && activeRow[0] !== $row[0]) {
            // activeRow.find('td.label-value').removeAttr('contenteditable');
            // activeRow.find('.save-label-button').hide();
            alert("Please save the current label before editing another.");
            return;
        }

        // Toggle contenteditable attribute for the row
        $row.find('td.label-value').each(function() {
            var contentEditable = $(this).attr('contenteditable');
            if (contentEditable === 'true') {
                // Save icon clicked
                $(this).removeAttr('contenteditable');
                $(this).removeClass('focus');

                if ($(ele).hasClass("save-label-button")) {
                    //console.log("Save button clicked");
                    saveLabel($row);
                } else if ($(ele).hasClass("cancel-label-button")) {
                    //console.log("Cancel button clicked");
                    $(this).html(valueBackup);
                }
            } else {
                // Edit icon clicked
                var value = $.trim($(this).text());
                //console.log("Old value: " + value);
                valueBackup = value;
                $(this).attr('contenteditable', 'true');
                $(this).addClass('focus');
                $(this).focus();
                document.execCommand('selectAll', false, null);
            }
        });

        toggleButtons($row);

        // Update the activeRow
        if ($row.find('.save-label-button').is(':hidden')) {
            activeRow = null;
        } else {
            activeRow = $row;
        }
    }

    /**
     * Toggles the buttons from hidden to visible and vice versa.
     * @param $row The row to perform the toggle.
     */
    function toggleButtons($row) {
        // Toggle icon display
        //$row.find('.label-button').toggle();
        $row.find('.save-label-button').toggle();
        $row.find('.edit-label-button').toggle();
        $row.find('.cancel-label-button').toggle();
        $row.find('.delete-label-button').toggle();
    }

    /**
     * Saves the value for the tag to the database.
     * @param $row The label row to save.
     */
    function saveLabel($row) {
        //console.log("Saving label");
        var td = $row.find('td.label-value');
        var value = $(td).text();
        var id = $(td).data('label-id');
        //console.log("Saving value: " + $.trim(value));
        //console.log("ID: " + id);
        const url = "${createLink(controller: 'label', action: 'saveLabel')}";
        var data = {
            labelName: $.trim(value),
            id: id
        }
        $.post(url, data)
        .done(function (data, status, xhr) {
            updateLabel($row, $.trim(value));
        })
        .fail(function(xhr, status, error) {
           //console.log("Couldn't delete tasks", status, error);
           alert("Error saving label. Please try again later.");
        });
    }

    $('td.label-value').keypress(function(event) {
        //console.log("keypress");
        var keycode = event.charCode || event.keyCode;
        if (keycode === 10 || keycode === 13) { // Enter key's keycode
            event.preventDefault();
            //console.log("Enter pressed");
            var saveButton = $(this).closest('tr').find('.save-label-button');
            if (saveButton.length > 0) {
                saveButton.trigger('click');
            }
        }
    });

    // Attach click event listeners to each icon
    $('.save-label-button').click(function(event) {
        //console.log("Save button clicked");
        event.stopPropagation(); // Prevent row click event from firing
        toggleEdit(this); // Toggle the display of the icon
    });

    // Attach click event listeners to each edit icon
    $('.edit-label-button').click(function(event) {
        event.stopPropagation(); // Prevent row click event from firing
        toggleEdit(this);
    });

    $('.cancel-label-button').click(function(event) {
        event.stopPropagation(); // Prevent row click event from firing
        //console.log('Cancel button clicked');
        toggleEdit(this);
    });

    $('.delete-label-button').click(function(event) {
        event.stopPropagation(); // Prevent row click event from firing
        //console.log('Delete button clicked');
        var $this = $(this);
        var href = $this.data('href');
        //console.log("href: " + href);

        bvp.confirm('${message(code: 'default.button.delete.confirm.message', default: 'Are you sure?', args: ['label'])}', function() {
            $.postGo(href);
            toggleEdit(this);
        });
    });

    $('#label-colour').on('change', function() {
        var colourValue = $(this).val();
        var newLabelColour = "badge--" + colourValue;
        $('#example-tag').removeClass(function(index, classes) {
            return classes.split(/\s+/).filter(function(cssClass) {
                return cssClass.indexOf('badge--') === 0;
            }).join(' ');
        }).addClass(newLabelColour);
    });

    $('#searchBox').on('input', function() {
        const searchTerm = $(this).val().toLowerCase();
        $('#label-list tbody tr.label-data').each(function() {
            const labelName = $(this).find('td.label-value').text().toLowerCase();
            if (labelName.indexOf(searchTerm) !== -1) {
                $(this).show();
            } else {
                $(this).hide();
            }
        });
    });

});
</asset:script>
</body>
</html>