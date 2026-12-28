const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

function createPage() {
    const view = fs.readFileSync(path.join(__dirname, '../../../grails-app/views/template/manageFields.gsp'), 'utf8');
    const script = view.match(/<asset:script type="text\/javascript">([\s\S]*?)<\/asset:script>/)[1];
    const clicks = {};
    const rowEvents = {};
    const managerEvents = {};
    const controls = ['btnAddField', 'btnPreviewTemplate', 'btnExportAsCSV', 'uploadFile', 'btnImportFromCSV', 'btnCleanUpOrdering', 'btnApplyMove']
        .map(id => ({
            id,
            disabled: false,
            dataset: new Proxy({}, {
                set(target, key, value) { target[key] = String(value); return true; }
            })
        }));
    const applyMove = controls[controls.length - 1];
    const importForm = {
        submitted: 0,
        addEventListener(event, handler) { this[event] = handler; }
    };
    const manager = {
        querySelector(selector) {
            assert.equal(selector, 'form[name="fieldImportForm"]');
            return importForm;
        },
        querySelectorAll() { return controls; },
        addEventListener(event, handler) { managerEvents[event] = handler; }
    };
    const rows = {
        rows: [],
        addEventListener(event, handler) { rowEvents[event] = handler; },
        querySelectorAll() { return []; },
        insertBefore(row, before) {
            this.rows.splice(this.rows.indexOf(row), 1);
            this.rows.splice(before ? this.rows.indexOf(before) : this.rows.length, 0, row);
        }
    };
    function row(id) {
        return {
            parentNode: rows,
            classList: { add() {}, remove() {} },
            getAttribute() { return id; },
            getBoundingClientRect() { return { top: 0, height: 10 }; },
            closest() { return this; },
            get nextSibling() { return rows.rows[rows.rows.indexOf(this) + 1] || null; }
        };
    }
    const first = row('1');
    const second = row('2');
    rows.rows.push(first, second);
    const table = {
        tBodies: [rows],
        closest(selector) { return selector === 'main' ? manager : null; },
        setAttribute() {}
    };
    let request;
    function $(selector) {
        if (selector === importForm) return { submit() { importForm.submitted++; } };
        if (typeof selector === 'object') return { ready(callback) { callback(); } };
        return {
            click(callback) { clicks[selector] = callback; },
            on() {}
        };
    }
    $.ajax = () => {
        request = {
            done(callback) { this.success = callback; return this; },
            fail(callback) { this.failure = callback; return this; },
            always(callback) { this.complete = callback; return this; }
        };
        return request;
    };
    const document = {
        querySelector() { return table; },
        getElementById(id) { return id === 'btnApplyMove' ? applyMove : {}; }
    };
    vm.runInNewContext(script, {
        $, document,
        bootstrap: { Modal: function() {} },
        bvp: { confirm(message, callback) { callback(); }, bindTooltips() {} }
    });
    return {
        clicks, controls, applyMove, importForm, managerEvents,
        reorder() {
            const handle = { closest() { return first; } };
            const transfer = { setData() {}, setDragImage() {} };
            rowEvents.dragstart({ target: { closest() { return handle; } }, dataTransfer: transfer });
            rowEvents.dragover({ target: second, clientY: 9, dataTransfer: transfer, preventDefault() {} });
            rowEvents.drop({ preventDefault() {} });
            return request;
        }
    };
}

test('import submits only the field import form', () => {
    const page = createPage();
    page.clicks['#btnImportFromCSV']({ preventDefault() {} });
    assert.equal(page.importForm.submitted, 1);
});

test('reordering disables header actions and guards form submission until the save finishes', () => {
    const page = createPage();
    page.controls[1].disabled = true;
    const request = page.reorder();
    assert.ok(page.controls.every(control => control.disabled));
    assert.equal(page.applyMove.disabled, true);

    let prevented = false;
    page.importForm.submit({ preventDefault() { prevented = true; } });
    assert.equal(prevented, true);

    request.complete();
    assert.equal(page.controls[0].disabled, false);
    assert.equal(page.controls[1].disabled, true);
    assert.equal(page.applyMove.disabled, false);
});
