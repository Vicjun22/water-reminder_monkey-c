import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Shared by the app, the background reminder service (spec 09) and the glance (spec 10).
// Storage keys, validated reads, local day number, units and the pure reminder
// decision. Kept minimal on purpose: background and glance have ~64 KB.
(:background :glance)
module Reminder {

    // Storage keys read outside the app. Same numbers as in Store
    // (checked by a test). Never reuse or renumber.
    const K_TOTAL = 1;
    const K_DAY = 2;
    const K_GOAL = 3;
    const K_NOTIF_ON = 13;          // Boolean
    const K_NOTIF_MODE = 14;        // MODE_STD / MODE_CUSTOM
    const K_NOTIF_START = 15;       // minutes since 0:00, step 30
    const K_NOTIF_END = 16;
    const K_NOTIF_INTERVAL = 17;    // minutes
    const K_LAST_LOG = 18;          // epoch seconds of the last water added
    const K_LAST_REMIND = 19;       // epoch seconds; written only by the background
    const K_BOTTLE = 23;            // v3: favorite bottle, ml
    const K_SMART = 26;             // v4: Boolean, smart goal on (default off)
    const K_SMART_EXTRA = 27;       // v4: ml added to today's goal by workouts (day = K_DAY)
    const K_UNITS = 30;             // 0.5.0: UNITS_*; absent / invalid = automatic (no migration)
    // 0.6.0 (schema v5)
    const K_STREAK = 5;             // read by the evening summary (record variant)
    const K_BEST = 6;
    const K_LAST_GOAL_DAY = 7;
    const K_NIGHT_DAY = 31;         // day of the last evening summary; written only by the background
    const K_REG_AT = 32;            // epoch s when the temporal event was registered (glance "next")
    const K_PACE = 33;              // Boolean, pace mode (absent = on)
    // 1.1.0 (schema v6)
    const K_QUICK = 40;             // Array<Number> of 1-6 quick amounts, ml, ascending; absent = default
    const K_NOTIF_DAYS = 42;        // active days, bit 0 = Sunday ... bit 6 = Saturday; absent = all
    const K_PAUSE_DAY = 43;         // day number with reminders paused ("Pause today"); other = none
    const K_WRIST = 47;             // 1.3.0: Boolean, remind only on the wrist (absent = off)

    const DAYS_ALL = 127;
    const DAYS_WEEKDAYS = 62;       // Monday-Friday
    const DAYS_WEEKEND = 65;        // Saturday + Sunday

    // Quick amounts (spec 13): ml 50-1500 step 50, oz 2-50 step 2, at most 6.
    const QUICK_MIN = 50;
    const QUICK_MAX = 1500;
    const QUICK_STEP = 50;
    const QUICK_OZ_MIN = 2;
    const QUICK_OZ_MAX = 50;
    const QUICK_OZ_STEP = 2;
    const QUICK_N = 6;
    const QUICK_ML = [200, 250, 300, 500, 750, 1000] as Array<Number>;
    const QUICK_OZ = [8, 12, 16, 20, 24, 32] as Array<Number>;

    const UNITS_AUTO = 0;           // follow the watch (weightUnits)
    const UNITS_METRIC = 1;
    const UNITS_IMPERIAL = 2;

    const MODE_STD = 0;
    const MODE_CUSTOM = 1;
    const STD_START = 480;          // 8:00
    const STD_END = 1320;           // 22:00
    const STD_INTERVAL = 60;
    const TIME_STEP = 30;
    const TIME_LAST = 1410;         // 23:30

    const GOAL_MIN = 1000;
    const GOAL_MAX = 6000;
    const GOAL_DEFAULT = 2500;
    const TOTAL_MAX = 99999;
    const STREAK_MAX = 99999;
    const ML_PER_OZ = 29.5735;
    const DAY_MAX = 0x7FFFFFFF;

    const BOTTLE_MIN = 100;
    const BOTTLE_MAX = 1500;
    const BOTTLE_DEFAULT = 500;

    // Notification action payload: [type, day number, epoch s of the notification, ml].
    const ACTION_ADD = 1;           // reminder
    const ACTION_POST = 2;          // post-workout question (v4)
    const ACTION_NIGHT = 3;         // evening summary (0.6.0)

    // Background decision (0.6.0).
    const DECIDE_NONE = 0;
    const DECIDE_REMIND = 1;
    const DECIDE_NIGHT = 2;
    const NIGHT_MIN = 60;           // evening window: [end - max(60, interval), end]
    const RECORD_MIN = 2;           // a new best streak counts only from 2 days (animation, summary)

    // Post-workout question only for workouts of at least 10 min.
    const POST_MIN_S = 600;
    const SMART_MAX = 1500;         // smart goal ceiling per day, ml

    // Tolerance so a slightly early recurring event is not taken as a duplicate.
    const REMIND_SLACK_S = 120;

    // Number in [lo, hi]; anything else (absent, wrong type, out of range) -> def.
    function readNum(key as Number, lo as Number, hi as Number, def as Number) as Number {
        var v = Application.Storage.getValue(key);
        if (v instanceof Number && v >= lo && v <= hi) {
            return v;
        }
        return def;
    }

    function readBool(key as Number, def as Boolean) as Boolean {
        var v = Application.Storage.getValue(key);
        return (v instanceof Boolean) ? v : def;
    }

    function isValidTime(m as Number) as Boolean {
        return m >= 0 && m <= TIME_LAST && m % TIME_STEP == 0;
    }

    function isValidInterval(m as Number) as Boolean {
        return m == 30 || m == 45 || m == 60 || m == 90 || m == 120 || m == 180;
    }

    // Effective [start, end, interval] in minutes from storage.
    // Standard mode, or a custom value that is invalid, falls back to 8:00-22:00 / 60.
    function schedule() as [Number, Number, Number] {
        if (readNum(K_NOTIF_MODE, MODE_STD, MODE_CUSTOM, MODE_STD) == MODE_CUSTOM) {
            var s = readNum(K_NOTIF_START, 0, TIME_LAST, -1);
            var e = readNum(K_NOTIF_END, 0, TIME_LAST, -1);
            var i = readNum(K_NOTIF_INTERVAL, 30, 180, -1);
            if (isValidTime(s) && isValidTime(e) && e >= s + TIME_STEP && isValidInterval(i)) {
                return [s, e, i];
            }
        }
        return [STD_START, STD_END, STD_INTERVAL];
    }

    // Days since 1970-01-01 for a local calendar date (proleptic Gregorian).
    // Independent of time zone and DST: consecutive dates always differ by 1.
    function dayNumber(year as Number, month as Number, day as Number) as Number {
        var y = (month <= 2) ? year - 1 : year;
        var era = (y >= 0 ? y : y - 399) / 400;
        var yoe = y - era * 400;
        var mp = (month + 9) % 12;
        var doy = (153 * mp + 2) / 5 + day - 1;
        var doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
        return era * 146097 + doe - 719468;
    }

    // Local day number for a moment.
    function dayOf(m as Time.Moment) as Number {
        var info = Gregorian.info(m, Time.FORMAT_SHORT);
        return dayNumber(info.year, info.month as Number, info.day);
    }

    // Today's total from storage: 0 if it belongs to another day.
    // One day ahead (time zone moved back) is still "today", as in the app.
    function todayTotal(today as Number) as Number {
        var d = readNum(K_DAY, 0, DAY_MAX, -1);
        if (d != today && d != today + 1) {
            return 0;
        }
        return readNum(K_TOTAL, 0, TOTAL_MAX, 0);
    }

    function goal() as Number {
        return readNum(K_GOAL, GOAL_MIN, GOAL_MAX, GOAL_DEFAULT);
    }

    // Goal in effect today: base + smart extra (only if on and stored for today).
    function goalToday(today as Number) as Number {
        var g = goal();
        if (!readBool(K_SMART, false)) {
            return g;
        }
        var d = readNum(K_DAY, 0, DAY_MAX, -1);
        if (d != today && d != today + 1) {
            return g;
        }
        return g + readNum(K_SMART_EXTRA, 0, SMART_MAX, 0);
    }

    // Post-workout decision (spec 09 B): duration in s, -1 = unknown (ask anyway).
    // Ignores the reminder window, the goal, the last log and the active days on purpose
    // (beta decision, 1.1.0); the caller passes notifOn && not paused today.
    function shouldAskPost(notifOn as Boolean, durSec as Number) as Boolean {
        return notifOn && (durSec < 0 || durSec >= POST_MIN_S);
    }

    function bottle() as Number {
        return readNum(K_BOTTLE, BOTTLE_MIN, BOTTLE_MAX, BOTTLE_DEFAULT);
    }

    // ---- Quick amounts (1.1.0, spec 13) ----

    // Validated quick amounts in ml: ascending, no repeats, 1-6 values in range.
    // Absent or nothing valid -> the default list of the unit in effect.
    // May return the QUICK_ML constant itself: never modify the result, copy with slice.
    function quick(imp as Boolean) as Array<Number> {
        var out = cleanQuick(Application.Storage.getValue(K_QUICK));
        if (out.size() > 0) {
            return out;
        }
        if (!imp) {
            return QUICK_ML;
        }
        out = [] as Array<Number>;
        for (var i = 0; i < QUICK_OZ.size(); i++) {
            out.add(ozToMl(QUICK_OZ[i]));
        }
        return out;
    }

    // Valid values of v (Numbers in [QUICK_MIN, QUICK_MAX]) sorted, without repeats,
    // the first QUICK_N; empty if v is not an array.
    function cleanQuick(v as Object?) as Array<Number> {
        var out = [] as Array<Number>;
        if (!(v instanceof Array)) {
            return out;
        }
        for (var i = 0; i < v.size() && i < 30; i++) {
            var e = v[i];
            if (e instanceof Number && e >= QUICK_MIN && e <= QUICK_MAX) {
                // insertion in order; repeats ignored (at most 6 kept, n is tiny)
                var j = 0;
                while (j < out.size() && out[j] < e) {
                    j++;
                }
                if (j == out.size() || out[j] != e) {
                    out = out.slice(0, j).add(e).addAll(out.slice(j, null));
                }
            }
        }
        return (out.size() > QUICK_N) ? out.slice(0, QUICK_N) : out;
    }

    // "Small cup" (2nd notification button): the first quick amount that does not show
    // as the favorite bottle in the unit in effect; -1 = none.
    function smallCup(list as Array<Number>, bottleMl as Number, imp as Boolean) as Number {
        var b = volNum(bottleMl, imp);
        for (var i = 0; i < list.size(); i++) {
            if (volNum(list[i], imp) != b) {
                return list[i];
            }
        }
        return -1;
    }

    // ---- Active days and "Pause today" (1.1.0, decision step 1b) ----

    // Day of the week of a day number, 0 = Sunday (1970-01-01 was a Thursday).
    function weekday(dayNum as Number) as Number {
        return ((dayNum % 7) + 11) % 7;
    }

    // Reminders may run on this day: active in the mask and not paused. Mask 0 (only by
    // invalid data; the menu never writes it) = reminders off.
    function dayActive(mask as Number, pauseDay as Number, dayNum as Number) as Boolean {
        return ((mask >> weekday(dayNum)) & 1) != 0 && pauseDay != dayNum;
    }

    // 0 is never written by the app: invalid like any other value -> all days (audit M2).
    function daysMask() as Number {
        return readNum(K_NOTIF_DAYS, 1, DAYS_ALL, DAYS_ALL);
    }

    function pauseDay() as Number {
        return readNum(K_PAUSE_DAY, 0, DAY_MAX, -1);
    }

    // Post-workout question from storage: reminders on and not paused today. The active
    // days do not apply (beta decision, 1.1.0).
    function postOn(today as Number) as Boolean {
        return readBool(K_NOTIF_ON, true) && pauseDay() != today;
    }

    // Step 1b from storage: today is an active day and not paused.
    function dayOn(today as Number) as Boolean {
        return dayActive(daysMask(), pauseDay(), today);
    }

    // ---- Units (spec 11): stored values are always ml; display follows the watch ----

    // Effective unit, the single decision point for app, glance and background (spec 11):
    // the user's choice in Settings, or the watch's weightUnits when automatic.
    function imperial() as Boolean {
        return imperialFor(readNum(K_UNITS, UNITS_AUTO, UNITS_IMPERIAL, UNITS_AUTO));
    }

    function imperialFor(choice as Number) as Boolean {
        if (choice == UNITS_METRIC) {
            return false;
        }
        if (choice == UNITS_IMPERIAL) {
            return true;
        }
        return deviceImperial();
    }

    // What "automatic" would use: watch set to statute units -> oz / lb.
    function deviceImperial() as Boolean {
        return System.getDeviceSettings().weightUnits == System.UNIT_STATUTE;
    }

    // ml -> oz, rounded (non-negative input).
    function mlToOz(ml as Number) as Number {
        return (ml / ML_PER_OZ + 0.5).toNumber();
    }

    // oz -> ml, rounded (non-negative input).
    function ozToMl(oz as Number) as Number {
        return (oz * ML_PER_OZ + 0.5).toNumber();
    }

    // Amount left in the display unit, never less than what is left (oz rounded up).
    function volLeft(ml as Number, imp as Boolean) as Number {
        if (!imp) {
            return ml;
        }
        var oz = (ml / ML_PER_OZ).toNumber();
        return (oz * ML_PER_OZ < ml) ? oz + 1 : oz;
    }

    // Volume as a whole number in the display unit.
    function volNum(ml as Number, imp as Boolean) as Number {
        return imp ? mlToOz(ml) : ml;
    }

    // Unit string for volumes (UnitMl / UnitOz, background scope).
    function volUnit(imp as Boolean) as String {
        return Application.loadResource(imp ? Rez.Strings.UnitOz : Rez.Strings.UnitMl) as String;
    }

    // True if `t` (epoch s, -1 = never) happened less than `win` seconds before `now`.
    // A time in the future (clock moved back) does not block.
    function isRecent(now as Number, t as Number, win as Number) as Boolean {
        if (t < 0) {
            return false;
        }
        var d = now - t;
        return d >= 0 && d < win;
    }

    // ---- Pace, evening summary and the background decision (0.6.0) ----

    // Where the user should be now: goal x elapsed fraction of the reminder window.
    // Integers only; before the start 0, after the end the whole goal.
    function paceTarget(goal as Number, nowMin as Number, startMin as Number, endMin as Number) as Number {
        var w = endMin - startMin;
        if (w <= 0) {
            return goal;
        }
        var e = nowMin - startMin;
        if (e < 0) {
            e = 0;
        } else if (e > w) {
            e = w;
        }
        return goal * e / w;
    }

    // Behind the pace by more than half an interval (tol = goal x I / 2W).
    function isBehind(total as Number, goal as Number, nowMin as Number, startMin as Number,
            endMin as Number, intervalMin as Number) as Boolean {
        var w = endMin - startMin;
        if (w <= 0) {
            return true;
        }
        return total < paceTarget(goal, nowMin, startMin, endMin) - goal * intervalMin / (2 * w);
    }

    // Evening window [end - max(60, I), end], never before the start of the window.
    function inNight(nowMin as Number, startMin as Number, endMin as Number, intervalMin as Number) as Boolean {
        var from = endMin - (intervalMin > NIGHT_MIN ? intervalMin : NIGHT_MIN);
        if (from < startMin) {
            from = startMin;
        }
        return nowMin >= from && nowMin <= endMin;
    }

    // Single record rule (animation and evening summary).
    function isNewRecord(oldBest as Number, newBest as Number) as Boolean {
        return newBest > oldBest && newBest >= RECORD_MIN;
    }

    // Streak reached if today's goal is met: a new record -> that value, else 0.
    function nightRecord(today as Number, streak as Number, lastGoalDay as Number, best as Number) as Number {
        var rec = ((lastGoalDay == today - 1) ? streak : 0) + 1;
        return isNewRecord(best, rec) ? rec : 0;
    }

    // Pace target for the reminder window sch = [start, end, interval]; -1 outside it
    // (no marker) or without a goal. Shared by the main ring and the glance.
    function paceAt(goal as Number, nowMin as Number, sch as [Number, Number, Number]) as Number {
        if (goal <= 0 || nowMin < sch[0] || nowMin > sch[1]) {
            return -1;
        }
        return paceTarget(goal, nowMin, sch[0], sch[1]);
    }

    // Asleep: [sleep, wake) in seconds since 0:00, across midnight if sleep > wake.
    function inSleep(nowS as Number, sleepS as Number, wakeS as Number) as Boolean {
        if (sleepS == wakeS) {
            return false;
        }
        if (sleepS < wakeS) {
            return nowS >= sleepS && nowS < wakeS;
        }
        return nowS >= sleepS || nowS < wakeS;
    }

    // Pure decision of one background run (CLAUDE.md, 9 steps; step 1, reminders off, is
    // checked by the caller). nowMin / times: local minutes; *Sec: epoch s, -1 = never.
    // DECIDE_NIGHT: evening summary (the caller marks the day); DECIDE_REMIND: normal reminder.
    // After the evening summary nothing else is shown that day (nightDone).
    // held = steps 3-4 (DND / sleep / off the wrist, 1.3.0 / workout). The caller may pass
    // false and check them only on a positive result: they never write anything, so the
    // outcome is the same (audit P2-3).
    function shouldRemind(nowMin as Number, startMin as Number, endMin as Number,
            total as Number, goal as Number, nowSec as Number, lastLog as Number,
            lastRemind as Number, intervalMin as Number, held as Boolean,
            pace as Boolean, nightDone as Boolean) as Number {
        // 2) outside the window, goal met, or the day already closed by the summary
        if (nowMin < startMin || nowMin > endMin || total >= goal || nightDone) {
            return DECIDE_NONE;
        }
        // 3) Do not disturb / sleep / off the wrist, 4) workout: nothing, nothing written
        // (the next run retries)
        if (held) {
            return DECIDE_NONE;
        }
        // 5) evening summary: once a day, ignores pace and "logged recently"
        if (inNight(nowMin, startMin, endMin, intervalMin)) {
            return DECIDE_NIGHT;
        }
        // 6) pace mode: only when behind
        if (pace && !isBehind(total, goal, nowMin, startMin, endMin, intervalMin)) {
            return DECIDE_NONE;
        }
        // 7) logged recently, 8) reminded recently
        var iv = intervalMin * 60;
        if (isRecent(nowSec, lastLog, iv) || isRecent(nowSec, lastRemind, iv - REMIND_SLACK_S)) {
            return DECIDE_NONE;
        }
        return DECIDE_REMIND;
    }

    // Glance (spec 10): epoch s of the next possible reminder, the first registration
    // + k x I at or after max(now, last reminder + I, last log + I, start) inside the window
    // of an active, not paused day (today or up to 7 days ahead); -1 = none.
    // With pace mode the start itself is skipped (nobody is behind at the start).
    // Times in the future (clock moved back) do not push it. regAt < 0 (unknown): the base.
    // Days ahead are dayStart + k x 86400 (an hour off across a DST change: display only).
    function nextRemind(nowSec as Number, dayStart as Number, today as Number,
            sch as [Number, Number, Number], regAt as Number, lastRemind as Number,
            lastLog as Number, pace as Boolean, mask as Number, paused as Number) as Number {
        var iv = sch[2] * 60;
        var base = nowSec;
        if (lastRemind >= 0 && lastRemind <= nowSec && lastRemind + iv > base) {
            base = lastRemind + iv;
        }
        if (lastLog >= 0 && lastLog <= nowSec && lastLog + iv > base) {
            base = lastLog + iv;
        }
        for (var k = 0; k <= 7; k++) {
            var ds = dayStart + k * 86400;
            if (dayActive(mask, paused, today + k)) {
                var next = fireAt(base, ds + sch[0] * 60, regAt, iv, pace);
                if (next <= ds + sch[1] * 60) {
                    return next;
                }
            }
        }
        return -1;
    }

    // First event time (regAt + k x I) at or after max(base, start); after the start with pace.
    function fireAt(base as Number, startS as Number, regAt as Number, iv as Number, pace as Boolean) as Number {
        var b = base;
        var minS = pace ? startS + 1 : startS;
        if (minS > b) {
            b = minS;
        }
        if (regAt >= 0 && regAt < b && iv > 0) {
            return regAt + ((b - regAt + iv - 1) / iv) * iv;
        }
        return b;
    }
}
