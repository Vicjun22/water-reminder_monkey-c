import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

// "On wrist only" (1.3.0, docs/offwrist-1.3.0.md). Wrist heart rate as the signal:
// the current value (main signal) or the newest samples of the history (confirmation).
// Any doubt (API missing, exception, no sample at all) -> on the wrist: never silences
// reminders by mistake. Nothing is stored. Not in the glance (it does not decide reminders).
(:background)
module Wrist {

    const AGE_S = 600;          // background: newest sample at most 10 min old
    const INVALID_HR = 255;     // ActivityMonitor.INVALID_HR_SAMPLE, local (audit M3)

    // Background, step 3: called only when a reminder would be shown and the setting is on.
    // Off the wrist = charging, or the newest sample is invalid (255) or older than 10 min.
    function off(info as Activity.Info?) as Boolean {
        var st = System.getSystemStats();
        return ((st has :charging) && st.charging == true) || !seen(AGE_S, 1, info);
    }

    // Wrist HR seen: current HR, or a valid sample among the newest scanMax ones not older
    // than maxAgeS. Background: (AGE_S, 1); app warning "No wrist HR": (2 h, up to 150).
    // info = Wrist.info() (the background shares it with the workout check).
    function seen(maxAgeS as Number, scanMax as Number, info as Activity.Info?) as Boolean {
        try {
            if (info == null || !(info has :currentHeartRate)) {
                return true;        // API missing: doubt
            }
            var hr = (info as Activity.Info).currentHeartRate;
            if ((hr != null && hr > 0) || !(Toybox has :ActivityMonitor)
                    || !(ActivityMonitor has :getHeartRateHistory)) {
                return true;        // current HR, or no history API: only charging counts
            }
            var it = ActivityMonitor.getHeartRateHistory(scanMax, true);
            var now = Time.now().value();
            for (var i = 0; i < scanMax; i++) {
                var s = it.next();
                var sHr = null;
                var age = 0;            // unknown time counts as recent
                if (s != null) {
                    sHr = s.heartRate;
                    var w = s.when;
                    age = (w == null) ? 0 : now - w.value();
                }
                var r = judge(sHr, age, maxAgeS, i == 0);
                if (r >= 0) {
                    return r == 1;
                }
            }
            return false;
        } catch (e) {
            return true;
        }
    }

    // Pure: what one history sample (newest first) says. 1 = HR seen, 0 = not seen,
    // -1 = invalid, look at the next one. sampleHr null = end of the history: none at
    // all is doubt -> seen (audit M1). ageS < 0 (clock moved back) counts as recent.
    function judge(sampleHr as Number?, ageS as Number, maxAgeS as Number, first as Boolean) as Number {
        if (sampleHr == null) {
            return first ? 1 : 0;
        }
        if (ageS > maxAgeS) {
            return 0;               // newest first: the rest is older
        }
        return (sampleHr > 0 && sampleHr != INVALID_HR) ? 1 : -1;
    }

    // Activity info once per run (null = API missing).
    function info() as Activity.Info? {
        return ((Toybox has :Activity) && (Activity has :getActivityInfo)) ? Activity.getActivityInfo() : null;
    }
}
