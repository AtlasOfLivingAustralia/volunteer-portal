const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

test('recalculation warns before submitting its separate form', () => {
    const view = fs.readFileSync(path.join(__dirname, '../../../grails-app/views/user/edit.gsp'), 'utf8');
    const handler = view.match(/\$\('#recalculate-scores'\)\.click\(function\(\) \{[\s\S]*?\n    \}\);/)[0];
    let click;
    let confirm;
    let submitted = 0;
    vm.runInNewContext(handler, {
        $(selector) {
            if (selector === '#recalculate-scores') return { click(callback) { click = callback; } };
            if (selector === '#recalculate-scores-form') return [{ submit() { submitted++; } }];
            throw new Error(`Unexpected selector: ${selector}`);
        },
        bvp: { confirm(message, callback) { confirm = { message, callback }; } }
    });

    click();
    assert.match(confirm.message, /unsaved edits.*discarded/i);
    assert.equal(submitted, 0);
    confirm.callback();
    assert.equal(submitted, 1);
});
