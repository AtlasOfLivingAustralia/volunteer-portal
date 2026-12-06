<g:if test="${!errors || errors.isEmpty()}">
    <div class="alert alert-info">No errors recorded for this task descriptor.</div>
</g:if>
<g:else>
    <div class="accordion" id="taskErrorsAccordion">
        <g:each in="${errors}" var="err" status="i">
            <div class="accordion-item">
                <h2 class="accordion-header" id="heading${i}">
                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#collapse${i}" aria-expanded="false" aria-controls="collapse${i}">
                        ${err?.type ?: 'Error'} - ${g.formatDate(date: err?.dateCreated, format:'dd/MM/yyyy HH:mm:ss')}
                    </button>
                </h2>
                <div id="collapse${i}" class="accordion-collapse collapse" aria-labelledby="heading${i}" data-bs-parent="#taskErrorsAccordion">
                    <div class="accordion-body">
                        <div class="overflow-auto" style="max-height: 400px;">
                            <p>${err?.message ?: err?.toString()}</p>
                            <pre class="fs-9">${err.stacktrace}</pre>
                        </div>
                    </div>
                </div>
            </div>
        </g:each>
    </div>


%{--    <div class="list-group">--}%
%{--        <g:each in="${errors}" var="err" status="i">--}%
%{--            <div class="list-group-item">--}%
%{--                <div class="d-flex w-100 justify-content-between">--}%
%{--                    <h6 class="mb-1">${err?.type ?: 'Error'}</h6>--}%
%{--                    <small class="text-muted">${g.formatDate(date: err?.dateCreated, format:'dd/MM/yyyy HH:mm:ss')}</small>--}%
%{--                </div>--}%
%{--                <p class="mb-1">${err?.message ?: err?.toString()}</p>--}%
%{--                <small class="text-muted stackTrace"><pre>${err.stacktrace}</pre></small>--}%
%{--            </div>--}%
%{--        </g:each>--}%
%{--    </div>--}%
</g:else>