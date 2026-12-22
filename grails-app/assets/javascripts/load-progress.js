//= require mustache
//= require_self
function loadProgress(config) {
    var baseline = null;
    var previousRemaining = null;
    var lastChange = null;
    var endTime = null;

    function poll() {
        $.ajax({
            url: config.loadProgressUrl,
            dataType: 'json',
            success: function (data) {
                var remaining = data.count - data.errorCount;
                var now = new Date();

                if (baseline === null || (previousRemaining !== null && remaining > previousRemaining)) {
                    baseline = remaining;
                    lastChange = now;
                    endTime = null;
                } else if (remaining < previousRemaining) {
                    var elapsed = now.getTime() - lastChange.getTime();
                    endTime = new Date(now.getTime() + elapsed / (previousRemaining - remaining) * remaining);
                    lastChange = now;
                }

                previousRemaining = remaining;
                data.remaining = remaining;
                data.hasBaseline = baseline > 0;
                data.progressPercent = baseline > 0 ? Math.round((baseline - remaining) * 100 / baseline) : 0;
                data.hasErrors = data.errorCount > 0;
                data.statusMessage = remaining > 0 ? 'Loading tasks' :
                    (data.hasErrors ? 'Loading finished with errors' : 'No tasks currently loading');
                data.finishEstimate = remaining > 0 ? (endTime && endTime > now ? formatTime(endTime) : 'Calculating...') : 'Not applicable';
                data.timeStartedFormatted = data.timeStarted ? formatTime(new Date(data.timeStarted)) : 'Not available';
                mu.updateTemplate(document.getElementById('load-progress'), 'load-progress-template', data);
                $('#load-progress-error').addClass('d-none');
            },
            error: function () {
                $('#load-progress-error').removeClass('d-none');
            },
            complete: function () {
                setTimeout(poll, 15000);
            }
        });
    }

    poll();
}

function pad(n) {
    return n < 10 ? '0' + n : n;
}

function formatTime(date) {
    return date.getFullYear() + '-' +
        pad(date.getMonth() + 1) + '-' +
        pad(date.getDate()) + ' ' +
        pad(date.getHours()) + ':' +
        pad(date.getMinutes()) + ':' +
        pad(date.getSeconds());
}
