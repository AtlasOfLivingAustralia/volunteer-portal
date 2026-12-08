package au.org.ala.volunteer

import grails.testing.services.ServiceUnitTest
import spock.lang.Specification

class ActivityMonitorServiceSpec extends Specification implements ServiceUnitTest<ActivityMonitorService> {

    void "no history returns collecting metrics for the requested window"() {
        when:
        def result = service.getRateOfChange(3_600_000L, 10, 6, 300_000L)

        then:
        result == [
                total: [delta: null, perMinute: null, baseline: null],
                active: [delta: null, perMinute: null, baseline: null],
                windowMinutes: 5.0,
                samples: 0
        ]
    }

    void "a snapshot at the current time still returns collecting metrics"() {
        given:
        service.recordSnapshot(3_600_000L, 10, 6)

        when:
        def result = service.getRateOfChange(3_600_000L, 10, 6)

        then:
        result.total == [delta: null, perMinute: null, baseline: null]
        result.active == [delta: null, perMinute: null, baseline: null]
        result.windowMinutes == 15.0
        result.samples == 1
    }

    void "snapshots are recorded at most once every ten seconds"() {
        given:
        service.recordSnapshot(1_000_000L, 10, 6)
        service.recordSnapshot(1_009_999L, 99, 99)
        service.recordSnapshot(1_010_000L, 12, 8)

        when:
        def result = service.getRateOfChange(1_020_000L, 14, 9, 10_000L)

        then:
        result.samples == 2
        result.total.baseline == 12
        result.active.baseline == 8
    }

    void "snapshots older than one hour are discarded but the exact cutoff is retained"() {
        given:
        service.recordSnapshot(1_000_000L, 100, 50)
        service.recordSnapshot(1_010_000L, 20, 10)
        service.recordSnapshot(4_610_000L, 25, 12)

        when:
        def result = service.getRateOfChange(4_610_000L, 25, 12, 3_600_000L)

        then:
        result.samples == 2
        result.total == [delta: 5, perMinute: 0.08, baseline: 20]
        result.active == [delta: 2, perMinute: 0.03, baseline: 10]
        result.windowMinutes == 60.0
    }

    void "the first snapshot inside the requested window is used as the baseline"() {
        given:
        service.recordSnapshot(2_000_000L, 100, 80)
        service.recordSnapshot(3_000_000L, 20, 10)
        service.recordSnapshot(3_300_000L, 25, 15)

        when:
        def result = service.getRateOfChange(3_600_000L, 30, 5)

        then:
        result.total == [delta: 10, perMinute: 1.0, baseline: 20]
        result.active == [delta: -5, perMinute: -0.5, baseline: 10]
        result.windowMinutes == 10.0
        result.samples == 3
    }

    void "a snapshot exactly at the requested window boundary is included"() {
        given:
        service.recordSnapshot(2_700_000L, 10, 5)
        service.recordSnapshot(2_710_000L, 20, 10)

        when:
        def result = service.getRateOfChange(3_600_000L, 25, 20)

        then:
        result.total == [delta: 15, perMinute: 1.0, baseline: 10]
        result.active == [delta: 15, perMinute: 1.0, baseline: 5]
        result.windowMinutes == 15.0
    }

    void "the oldest retained snapshot is used when no snapshot is inside the window"() {
        given:
        service.recordSnapshot(1_800_000L, 10, 8)
        service.recordSnapshot(2_400_000L, 15, 10)

        when:
        def result = service.getRateOfChange(3_600_000L, 40, 2)

        then:
        result.total == [delta: 30, perMinute: 1.0, baseline: 10]
        result.active == [delta: -6, perMinute: -0.2, baseline: 8]
        result.windowMinutes == 30.0
    }

    void "unchanged counts produce zero deltas and rates"() {
        given:
        service.recordSnapshot(3_000_000L, 0, 0)

        when:
        def result = service.getRateOfChange(3_600_000L, 0, 0)

        then:
        result.total == [delta: 0, perMinute: 0.0, baseline: 0]
        result.active == [delta: 0, perMinute: 0.0, baseline: 0]
    }

    void "elapsed time is clamped to one second when calculating rates"() {
        given:
        service.recordSnapshot(3_600_000L, 1, 1)

        when:
        def result = service.getRateOfChange(3_600_001L, 2, 0)

        then:
        result.total == [delta: 1, perMinute: 60.0, baseline: 1]
        result.active == [delta: -1, perMinute: -60.0, baseline: 1]
        result.windowMinutes == 0.0
    }
}
