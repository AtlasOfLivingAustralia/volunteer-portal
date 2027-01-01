const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

test('query presets update both editors when the preset button is clicked', () => {
    const view = fs.readFileSync(path.join(__dirname, '../../../grails-app/views/admin/tools.gsp'), 'utf8');
    const scripts = [...view.matchAll(/<asset:script type='text\/javascript'>([\s\S]*?)<\/asset:script>/g)];
    const editors = {};
    let presetHandler;
    function $(selector) {
        if (selector === '#set-query') {
            return { on(event, target, handler) {
                assert.equal(event, 'click');
                assert.equal(target, 'button');
                presetHandler = handler;
            } };
        }
        return { ready() {}, click() {} };
    }
    const document = { getElementById(id) { return { id }; } };
    const CodeMirror = {
        fromTextArea(element) {
            const editor = { getDoc() { return { setValue(value) { editor.value = value; } }; } };
            editors[element.id] = editor;
            return editor;
        }
    };
    vm.runInNewContext(scripts[1][1], { $, document, CodeMirror });

    let prevented = false;
    presetHandler.call({ dataset: { query: 'projectId' } }, {
        target: {},
        preventDefault() { prevented = true; }
    });

    assert.equal(prevented, true);
    assert.deepEqual(JSON.parse(editors.query.value), { constant_score: { filter: { term: { projectid: 0 } } } });
    assert.equal(editors.aggregation.value, '');
});
