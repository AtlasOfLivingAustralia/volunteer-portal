package au.org.ala.volunteer

import java.util.concurrent.ConcurrentLinkedDeque

class ActivityMonitorService {
    private final ConcurrentLinkedDeque<Map<String, Object>> history = new ConcurrentLinkedDeque<>()
    private static final long MAX_AGE_MS = 60 * 60 * 1000L // keep 60 mins

    void recordSnapshot(long nowMs, int totalOnline, int activeCount) {
        def last = history.peekLast()
        if (!last || (nowMs - (last.ts as long)) >= 10_000L) {
            history.addLast([ts: nowMs, total: totalOnline, active: activeCount])
        }
        long cutoff = nowMs - MAX_AGE_MS
        while (!history.isEmpty() && ((history.peekFirst().ts as long) < cutoff)) {
            history.pollFirst()
        }
    }

    Map getRateOfChange(long nowMs, int currentTotal, int currentActive, long windowMs = 15 * 60 * 1000L) {
        long targetTs = nowMs - windowMs
        def baseline = history.find { (it.ts as long) >= targetTs } ?: history.peekFirst()
        if (!baseline || ((baseline.ts as long) >= nowMs)) {
            return [
                    total : [delta: null, perMinute: null, baseline: null],
                    active: [delta: null, perMinute: null, baseline: null],
                    windowMinutes: (windowMs / 60_000d).round(1),
                    samples      : history.size()
            ]
        }

        long elapsedMs = nowMs - (baseline.ts as long)
        double elapsedMinutes = Math.max(elapsedMs / 60_000d, 1d / 60d)

        int totalDelta = currentTotal - ((baseline.total ?: 0) as int)
        int activeDelta = currentActive - ((baseline.active ?: 0) as int)

        return [
                total : [
                        delta   : totalDelta,
                        perMinute: (totalDelta / elapsedMinutes).round(2),
                        baseline: baseline.total
                ],
                active: [
                        delta   : activeDelta,
                        perMinute: (activeDelta / elapsedMinutes).round(2),
                        baseline: baseline.active
                ],
                windowMinutes: (elapsedMinutes).round(1),
                samples      : history.size()
        ]
    }
}