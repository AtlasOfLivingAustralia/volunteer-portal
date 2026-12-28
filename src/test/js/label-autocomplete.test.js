const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

const source = fs.readFileSync(
    path.join(__dirname, '../../../grails-app/assets/javascripts/label-autocomplete.js'), 'utf8');

function initialiseAutocomplete(displayKey, showAllResults) {
    let dataset;
    let selected;
    const menuClasses = new Set();
    const handlers = {};
    const input = {
        typeahead(options, data) { dataset = data; },
        siblings(selector) {
            assert.equal(selector, '.tt-menu');
            return { addClass(name) { menuClasses.add(name); } };
        },
        on(event, handler) { handlers[event] = handler; }
    };
    function Bloodhound(options) { this.options = options; }
    Bloodhound.tokenizers = { obj: { whitespace() {} }, whitespace() {} };
    const context = {
        $(selector) {
            assert.equal(selector, '#search');
            return input;
        },
        Bloodhound
    };
    vm.runInNewContext(source, context);
    context.labelAutocomplete('#search', '/users', '#spinner', item => { selected = item; },
        displayKey, showAllResults);
    return { dataset, handlers, menuClasses, selected: () => selected };
}

test('user autocomplete allows every remote match in a scrollable menu and preserves selection', () => {
    const { dataset, handlers, menuClasses, selected } = initialiseAutocomplete('displayName', true);
    const matches = Array.from({ length: 30 }, (_, id) => ({ id, displayName: `User ${id}` }));

    const suggestions = matches.slice(0, dataset.limit);
    handlers['typeahead:select']({}, suggestions[29]);

    assert.deepEqual(suggestions, matches);
    assert.equal(selected(), matches[29]);
    assert.equal(dataset.display, 'displayName');
    assert.ok(menuClasses.has('tt-menu-scrollable'));
});

test('other autocomplete searches retain their default result limit and menu', () => {
    const { dataset, menuClasses } = initialiseAutocomplete();
    const matches = Array.from({ length: 30 }, (_, id) => ({ value: `Label ${id}` }));

    const suggestions = matches.slice(0, dataset.limit);

    assert.deepEqual(suggestions, matches.slice(0, 5));
    assert.equal(dataset.display, 'value');
    assert.equal(menuClasses.size, 0);
});
