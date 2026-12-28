const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

test('institutions admin navigation reveals its submenu and marks the section active', () => {
    const script = fs.readFileSync(
        path.join(__dirname, '../../../grails-app/assets/javascripts/digivol-admin.js'),
        'utf8'
    );
    const toggles = [];
    const classes = [];
    const currentLink = {
        classList: {
            add(value) { classes.push(`add:${value}`); },
            remove(value) { classes.push(`remove:${value}`); }
        },
        setAttribute(name, value) { this[name] = value; }
    };
    const institutionsMenu = {
        classList: {
            toggle(name, force) { toggles.push([name, force]); }
        }
    };
    const nav = {
        querySelector(selector) {
            assert.equal(selector, '[data-nav="institutions"]');
            return currentLink;
        },
        querySelectorAll() { return []; }
    };
    const sidebar = {
        addEventListener() {},
        removeAttribute() {}
    };
    const filter = { addEventListener() {} };
    const noMatch = { classList: { toggle() {} } };
    const nodes = {
        adminSidebarNav: nav,
        adminSidebar: sidebar,
        sidebarToolFilter: filter,
        sidebarNoMatch: noMatch,
        institutionsMenu
    };
    const document = {
        getElementById(id) { return nodes[id]; },
        querySelector(selector) {
            assert.equal(selector, 'meta[name="admin-nav"]');
            return { content: 'institutions' };
        }
    };

    vm.runInNewContext(script, {
        document,
        window: { matchMedia() { return { matches: false, addEventListener() {} }; } },
        bootstrap: { Offcanvas: { getInstance() { return null; } } }
    });

    assert.deepEqual(toggles, [['d-none', false]]);
    assert.deepEqual(classes, ['remove:text-danger', 'add:active']);
    assert.equal(currentLink['aria-current'], 'page');
});
