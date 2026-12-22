const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

function templateSelectOptions() {
    const script = fs.readFileSync(path.join(__dirname, '../../../grails-app/assets/javascripts/template-select.js'), 'utf8');
    let options;
    const context = {
        document: { querySelector: () => ({ value: '1' }) },
        TomSelect: function (selector, config) {
            assert.equal(selector, '#template');
            options = config;
        }
    };
    vm.runInNewContext(script, context);
    context.initTemplateSelect('#template');
    return options;
}

test('template selector is single-select and searches labels and view names', () => {
    const options = templateSelectOptions();
    assert.equal(options.maxItems, 1);
    assert.equal(options.maxOptions, null);
    assert.equal(options.create, false);
    assert.equal(options.hideSelected, false);
    assert.deepEqual(Array.from(options.searchField), ['text', 'viewName']);
    assert.deepEqual(Array.from(options.sortField, field => field.field), ['selectionOrder', '$score', '$order']);
    assert.equal(options.render.item, undefined);
});

test('changing selection updates option order without removing option data', () => {
    const options = templateSelectOptions();
    const control = {
        options: {
            '1': { value: '1', selectionOrder: '0', viewName: 'first' },
            '2': { value: '2', selectionOrder: '1', viewName: 'second' }
        },
        updateOption(value, data) { this.options[value] = data; }
    };
    options.onChange.call(control, '2');
    assert.equal(control.options['1'].selectionOrder, 1);
    assert.equal(control.options['2'].selectionOrder, 0);
    assert.equal(control.options['2'].viewName, 'second');
    options.onChange.call(control, '1');
    assert.equal(control.options['1'].selectionOrder, 0);
    assert.equal(control.options['2'].selectionOrder, 1);
});

test('dropdown renders escaped status before the optional view name', () => {
    const options = templateSelectOptions();
    const escape = value => value.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
    assert.equal(options.render.option({ text: 'Bird <name>', status: 'Current, <Global>', viewName: 'view<&>' }, escape),
        '<div><div>Bird &lt;name&gt;</div><small class="text-muted">Current, &lt;Global&gt; | View: view&lt;&amp;&gt;</small></div>');
    assert.equal(options.render.option({ text: 'Bird', status: 'Unassigned', viewName: '' }, escape),
        '<div><div>Bird</div><small class="text-muted">Unassigned</small></div>');
    assert.equal(options.render.option({ text: 'Bird', status: '', viewName: 'view' }, escape),
        '<div><div>Bird</div><small class="text-muted">View: view</small></div>');
    assert.equal(options.render.option({ text: 'Bird', status: '', viewName: '' }, escape), '<div><div>Bird</div></div>');
});
