import Toybox.Lang;
import Toybox.Time;
import Toybox.UserProfile;

// Reads the watch's activity history (UserProfile permission): only start time and
// duration of activities, nothing else. Workouts never calls getProfile(); only
// ReminderService.quiet() reads getProfile(), and only sleepTime / wakeTime (CLAUDE.md).
// Used by the app (smart goal) and by the background (post-workout question).
// Never builds a list of the whole history: at most MAX_ITEMS entries are visited
// and only what is needed is kept (audit B4 / performance P2-1).
// Every access is guarded: missing API, null field or exception -> no data.
(:background)
module Workouts {

    const MAX_ITEMS = 30;           // entries visited per call (memory / watchdog bound)
    const DUR_MAX = 86400;          // a workout never counts for more than 24 h (audit B2)
    const FUTURE_SLACK = 3600;      // a start more than 1 h in the future is invalid

    // Some firmware report UserActivity.startTime on the Garmin epoch (1989-12-31).
    const GARMIN_EPOCH_OFFSET = 631065600;

    // Start in Unix seconds, or -1 if invalid. Epoch rule (does not expire): of the raw
    // value and the raw value shifted by the Garmin epoch offset, take the one closer to
    // now that is not in the future (+1 h slack).
    function startOf(raw as Number, nowSec as Number) as Number {
        var limit = nowSec + FUTURE_SLACK;
        var shifted = raw + GARMIN_EPOCH_OFFSET;
        var okRaw = raw > 0 && raw <= limit;
        var okShift = shifted > 0 && shifted <= limit;
        if (okRaw && okShift) {
            return (nowSec - raw < nowSec - shifted) ? raw : shifted;
        }
        if (okShift) {
            return shifted;
        }
        return okRaw ? raw : -1;
    }

    function durOf(d as Number) as Number {
        return (d > DUR_MAX) ? DUR_MAX : d;
    }

    function iterator() as UserProfile.UserActivityHistoryIterator? {
        if (!(Toybox has :UserProfile) || !(UserProfile has :getUserActivityHistory)) {
            return null;
        }
        return UserProfile.getUserActivityHistory();
    }

    // Activities started in [fromSec, now + 1 h] as [startSec, durSec] (smart goal: today).
    function since(fromSec as Number, nowSec as Number) as Array<[Number, Number]> {
        var out = [] as Array<[Number, Number]>;
        try {
            var it = iterator();
            if (it == null) {
                return out;
            }
            var a = it.next();
            for (var n = 0; a != null && n < MAX_ITEMS; n++) {
                var st = a.startTime;
                var du = a.duration;
                if (st != null && du != null && du.value() > 0) {
                    var s = startOf(st.value(), nowSec);
                    if (s >= fromSec) {
                        out.add([s, durOf(du.value())]);
                    }
                }
                a = it.next();
            }
        } catch (e) {
            return [] as Array<[Number, Number]>;
        }
        return out;
    }

    // Duration of the workout that just ended: the newest activity (kept while
    // iterating, nothing stored), if it ended in the last 2 h; otherwise -1 (unknown:
    // the history may not have it yet).
    function lastDuration(nowSec as Number) as Number {
        var best = -1;
        var dur = -1;
        try {
            var it = iterator();
            if (it == null) {
                return -1;
            }
            var a = it.next();
            for (var n = 0; a != null && n < MAX_ITEMS; n++) {
                var st = a.startTime;
                var du = a.duration;
                if (st != null && du != null && du.value() > 0) {
                    var s = startOf(st.value(), nowSec);
                    if (s > best) {
                        best = s;
                        dur = durOf(du.value());
                    }
                }
                a = it.next();
            }
        } catch (e) {
            return -1;
        }
        if (best < 0 || nowSec - (best + dur) > 7200) {
            return -1;
        }
        return dur;
    }
}
