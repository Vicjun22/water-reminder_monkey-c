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
    const DAY_MAX = 0x7FFFFFFF;

    const BOTTLE_MIN = 100;
    const BOTTLE_MAX = 1500;
    const BOTTLE_DEFAULT = 500;

    // Notification action payload: [type, day number, epoch s of the notification].
    const ACTION_ADD = 1;           // reminder
    const ACTION_POST = 2;          // post-workout question (v4)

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
    // Ignores the reminder window, the goal and the last log on purpose.
    function shouldAskPost(notifOn as Boolean, durSec as Number) as Boolean {
        return notifOn && (durSec < 0 || durSec >= POST_MIN_S);
    }

    function bottle() as Number {
        return readNum(K_BOTTLE, BOTTLE_MIN, BOTTLE_MAX, BOTTLE_DEFAULT);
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
        return (ml / 29.5735 + 0.5).toNumber();
    }

    // oz -> ml, rounded (non-negative input).
    function ozToMl(oz as Number) as Number {
        return (oz * 29.5735 + 0.5).toNumber();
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

    // Pure decision: should a reminder be shown now?
    // nowMin: local minutes since 0:00. Times in epoch seconds, -1 = never.
    function shouldRemind(nowMin as Number, startMin as Number, endMin as Number,
            total as Number, goal as Number, nowSec as Number, lastLog as Number,
            lastRemind as Number, intervalSec as Number, inActivity as Boolean) as Boolean {
        if (nowMin < startMin || nowMin > endMin) {
            return false;
        }
        if (total >= goal) {
            return false;
        }
        if (inActivity) {
            return false;
        }
        if (isRecent(nowSec, lastLog, intervalSec)) {
            return false;
        }
        if (isRecent(nowSec, lastRemind, intervalSec - REMIND_SLACK_S)) {
            return false;
        }
        return true;
    }
}
