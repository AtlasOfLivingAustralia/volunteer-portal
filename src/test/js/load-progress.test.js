const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

function createPoller() {
    let request;
    let timer;
    let rendered;
    let errorVisible = false;
    let now = 0;
    class FakeDate extends Date {
        constructor(value) {
            super(value === undefined ? now : value);
        }
    }
    const $ = () => ({
        addClass() { errorVisible = false; },
        removeClass() { errorVisible = true; }
    });
    $.ajax = options => { request = options; };
    const context = {
        $,
        Date: FakeDate,
        document: { getElementById: () => ({}) },
        mu: { updateTemplate(node, template, data) { rendered = { ...data }; } },
        setTimeout(callback, delay) {
            assert.equal(delay, 15000);
            timer = callback;
        }
    };
    vm.createContext(context);
    vm.runInContext(fs.readFileSync(path.join(__dirname, '../../../grails-app/assets/javascripts/load-progress.js'), 'utf8'), context);
    context.loadProgress({ loadProgressUrl: '/progress' });
    return {
        success(count, errorCount = 0) {
            request.success({ count, errorCount, retryCount: 0, timeStarted: 1 });
            request.complete();
        },
        fail() {
            request.error();
            request.complete();
        },
        next() {
            now += 15000;
            timer();
        },
        get rendered() { return rendered; },
        get errorVisible() { return errorVisible; }
    };
}

test('polls every 15 seconds and reports observed progress including failures', () => {
    const poller = createPoller();
    poller.success(100);
    assert.equal(poller.rendered.progressPercent, 0);
    poller.next();
    poller.success(55, 5);
    assert.equal(poller.rendered.remaining, 50);
    assert.equal(poller.rendered.progressPercent, 50);
    poller.next();
    poller.success(5, 5);
    assert.equal(poller.rendered.progressPercent, 100);
    assert.equal(poller.rendered.statusMessage, 'Loading finished with errors');
});

test('reports refresh errors and recovers on the next poll', () => {
    const poller = createPoller();
    poller.fail();
    assert.equal(poller.errorVisible, true);
    poller.next();
    poller.success(0);
    assert.equal(poller.errorVisible, false);
    assert.equal(poller.rendered.hasBaseline, false);
    assert.equal(poller.rendered.statusMessage, 'No tasks currently loading');
});

test('resets progress if the queue grows and does not report a past completion estimate', () => {
    const poller = createPoller();
    poller.success(20);
    poller.next();
    poller.success(10);
    assert.equal(poller.rendered.progressPercent, 50);
    poller.next();
    poller.success(10);
    assert.equal(poller.rendered.finishEstimate, 'Calculating...');
    poller.next();
    poller.success(15);
    assert.equal(poller.rendered.progressPercent, 0);
});
