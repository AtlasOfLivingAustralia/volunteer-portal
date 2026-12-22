const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

function createPage(institution = '', selected = '') {
    const view = fs.readFileSync(path.join(__dirname, '../../../grails-app/views/project/create.gsp'), 'utf8');
    let script = view.match(/<asset:script type="text\/javascript" asset-defer="">([\s\S]*?)<\/asset:script>/)[1];
    script = script.replace("${params.long('template') ?: ''}", selected)
        .replace(/\$\{createLink\(controller: 'institution', action: 'index'\)\}/g, '/institution')
        .replace(/\$\{createLink\(controller: 'template', action: 'templatesForInstitution'\)\}/g, '/templates');
    const elements = {
        '#institutionId': { value: institution },
        '#institution-link': {},
        '#template-load-error': { hidden: true },
        '#shortDescription': { value: '' },
        '#count_message': {}
    };
    const requests = [];
    const control = {
        options: {},
        groups: {},
        value: '',
        lock() { this.locked = true; },
        unlock() { this.locked = false; },
        clear() { this.value = ''; },
        clearOptions() { this.options = {}; },
        clearOptionGroups() { this.groups = {}; },
        addOptionGroup(id, data) { this.groups[id] = data; },
        addOption(data) { this.options[data.value] = data; },
        setValue(value) { this.value = value; }
    };
    function $(selector) {
        if (typeof selector === 'object') return { ready: fn => fn() };
        const el = elements[selector];
        return {
            val: () => el.value,
            change(fn) { el.change = fn; },
            keyup() {},
            prop(key, value) { el[key] = value; },
            attr(key, value) { el[key] = value; },
            html() {},
            addClass() {},
            removeClass() {}
        };
    }
    $.get = ({ url }) => {
        const request = {
            url,
            done(fn) { this.success = fn; return this; },
            fail(fn) { this.failure = fn; return this; },
            abort() { this.aborted = true; }
        };
        requests.push(request);
        return request;
    };
    vm.runInNewContext(script, { $, document: {}, initTemplateSelect: () => control });
    return {
        control, requests, elements,
        changeInstitution(value) {
            elements['#institutionId'].value = value;
            elements['#institutionId'].change.call({ value });
        }
    };
}

const row = (id, category, flags = {}) => ({
    category,
    unassigned: !!flags.unassigned,
    template: { id, name: `Template ${id}`, viewName: `view${id}`, isGlobal: !!flags.global, isHidden: !!flags.hidden }
});

test('requires an institution and loads grouped, searchable template data', () => {
    const page = createPage();
    assert.equal(page.control.locked, true);
    assert.equal(page.requests.length, 0);
    page.changeInstitution('10');
    assert.equal(page.control.locked, true);
    assert.equal(page.requests[0].url, '/templates/10');
    page.requests[0].success([row(1, 'c1', { global: true, unassigned: true }), row(2, 'c2', { hidden: true })]);
    assert.equal(page.control.locked, false);
    assert.equal(page.control.options['1'].viewName, 'view1');
    assert.equal(page.control.options['1'].status, 'Global, Unassigned');
    assert.equal(page.control.options['2'].status, 'Hidden');
    assert.equal(page.control.options['1'].optgroup, 'c1');
    assert.equal(page.control.groups.c2.label, 'Hidden Templates');
    page.changeInstitution('');
    assert.equal(page.control.locked, true);
    assert.equal(Object.keys(page.control.options).length, 0);
    assert.equal(page.elements['#institution-link'].href, '#');
});

test('restores a submitted template only for the initially selected institution', () => {
    const page = createPage('10', '2');
    page.requests[0].success([row(1, 'c1'), row(2, 'c3')]);
    assert.equal(page.control.value, '2');
    assert.equal(page.control.options['2'].selectionOrder, 0);
    page.changeInstitution('11');
    page.requests[1].success([row(2, 'c3')]);
    assert.equal(page.control.value, '');
    assert.equal(page.control.options['2'].selectionOrder, 1);
});

test('ignores stale requests and reports load failures without unlocking', () => {
    const page = createPage();
    page.changeInstitution('10');
    page.changeInstitution('11');
    assert.equal(page.requests[0].aborted, true);
    page.requests[0].success([row(1, 'c1')]);
    assert.equal(Object.keys(page.control.options).length, 0);
    page.requests[1].failure({}, 'error');
    assert.equal(page.control.locked, true);
    assert.equal(page.elements['#template-load-error'].hidden, false);
    page.changeInstitution('10');
    assert.equal(page.elements['#template-load-error'].hidden, true);
    page.requests[2].success([row(3, 'c4', { unassigned: true })]);
    assert.equal(page.control.locked, false);
    assert.equal(page.control.options['3'].status, 'Unassigned');
});
