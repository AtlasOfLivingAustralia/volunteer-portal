function initTemplateSelect(selector) {
    let selectedTemplate = document.querySelector(selector).value;
    return new TomSelect(selector, {
        create: false,
        maxItems: 1,
        maxOptions: null,
        hideSelected: false,
        searchField: ['text', 'viewName'],
        sortField: [
            {field: 'selectionOrder'},
            {field: '$score', direction: 'desc'},
            {field: '$order'}
        ],
        onChange: function (value) {
            if (selectedTemplate && this.options[selectedTemplate]) {
                this.updateOption(selectedTemplate, Object.assign({}, this.options[selectedTemplate], {selectionOrder: 1}));
            }
            if (value && this.options[value]) {
                this.updateOption(value, Object.assign({}, this.options[value], {selectionOrder: 0}));
            }
            selectedTemplate = value;
        },
        render: {
            option: function (data, escape) {
                const details = [];
                if (data.status) details.push(escape(data.status));
                if (data.viewName) details.push('View: ' + escape(data.viewName));
                return '<div><div>' + escape(data.text) + '</div>' +
                    (details.length ? '<small class="text-muted">' + details.join(' | ') + '</small>' : '') +
                    '</div>';
            }
        }
    });
}
