<%@ page import="au.org.ala.volunteer.TemplateField" %>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
    <meta name="layout" content="digivol-admin"/>
    <meta name="admin-nav" content="validation-rules">
    <g:set var="entityName" value="${message(code: 'validationRule.label', default: 'Validation Rule')}"/>
    <title><cl:pageTitle title="${message(code: 'default.validationRuleList.label', default: 'Manage Validation Rules')}"/></title>
</head>

<body>
<cl:adminHeaderContent title="${message(code: 'default.validationRuleList.label', default: 'Manage Validation Rules')}" hideTitle="true">
    <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 pb-3 mb-3">
        <div>
            <h1 class="h3 mb-1">${message(code: 'default.validationRuleList.label', default: 'Manage Validation Rules')}</h1>
            <p class="text-body-secondary mb-0">Manage validation patterns applied to transcription values.</p>
        </div>
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <button type="button" class="btn btn-outline-secondary"
                    data-bs-toggle="collapse" data-bs-target="#aboutPage"
                    aria-expanded="false" aria-controls="aboutPage">
                <i class="bi bi-info-circle me-1" aria-hidden="true"></i>About this page
            </button>
            <a href="${createLink(action: 'addRule')}" class="btn btn-primary">
                <i class="bi bi-plus-lg me-1" aria-hidden="true"></i>Add new rule
            </a>
        </div>
    </div>
</cl:adminHeaderContent>

<div>
    <div class="collapse" id="aboutPage">
        <div class="card shadow-sm mb-4">
            <div class="card-body small">
                <p>Validation rules define patterns used to check values entered during transcription.</p>
                <p class="mb-0">Select a rule to edit it, or use the delete action to remove a rule.</p>
            </div>
        </div>
    </div>

    <div class="card shadow-sm">
        <div class="card-header bg-body-tertiary pt-3 pb-2">
            <div class="row">
                <div class="col-12">
                    <web:badge badge="default" class="me-1">${formatNumber(number: totalCount ?: 0, format: '###,###')} Validation Rules found</web:badge>
                </div>
            </div>
        </div>
        <div class="card-body">
            <div class="row">
                <div class="col-md-12 table-responsive">
                    <table class="table table-hover align-middle border-top">
                        <thead class="table-light">
                        <tr class="fs-7 text-uppercase text-muted border-bottom">
                            <g:sortableColumn property="name" title="${message(code: 'validationRule.name.label', default: 'Rule')}"/>
                            <g:sortableColumn property="regularExpression"
                                              title="${message(code: 'validationRule.regularExpression.label', default: 'Pattern')}"/>
                            <g:sortableColumn property="testEmptyValues"
                                              title="${message(code: 'validationRule.testEmptyValues.label', default: 'Test empty values')}"/>
                            <g:sortableColumn property="description"
                                              title="${message(code: 'validationRule.description.label', default: 'Description')}"/>
                            <g:sortableColumn property="message"
                                              title="${message(code: 'validationRule.message.label', default: 'Message')}"/>
                            <th/>
                        </tr>
                        </thead>
                        <tbody class="fs-7">
                        <g:each in="${validationRules}" status="i" var="rule">
                            <tr>
                                <td><g:link action="edit" id="${rule.id}">${rule.name}</g:link></td>
                                <td class="fs-8 fw-mono text-nowrap">${rule.regularExpression}</td>
                                <td>${rule.testEmptyValues ? 'Yes' : 'No'}</td>
                                <td>${rule.description}</td>
                                <td class="text-muted">${rule.message}</td>
                                <td class="text-end" style="width: 90px;">
                                    <a href="${createLink(controller: 'validationRule', action: 'delete', id: rule.id)}"
                                       class="btn btn-sm btn-danger delete-button" title="Delete rule ${rule.name}" aria-label="Delete rule ${rule.name}"><i
                                            class="bi bi-x-lg" aria-hidden="true"></i></a>
                                </td>
                            </tr>
                        </g:each>
                        </tbody>
                    </table>

                    <cl:paginate total="${totalCount}"/>

                </div>
            </div>
        </div>
    </div>
</div>

<asset:script>
    $(function() {
        $('a.delete-button').on('click', function(e) {
            e.preventDefault();
            var self = this;
            bvp.confirm('${message(code: 'default.button.delete.confirm.message', default: 'Are you sure?', args: ['validation rule'])}', function () {
                window.location.href = $(self).attr('href');
            });
        });
    });
</asset:script>
</body>
</html>
