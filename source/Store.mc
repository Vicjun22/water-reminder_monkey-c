import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

// Persistent data (Application.Storage) with schema version, migration and validation.
// Values are cached in memory; every write goes straight to Storage.
module Store {

    // v1: Etapa 1. v2: Etapa 2 (reminders, goal animation day, app sounds, last log).
    // v3: Etapa 3 (weight in tenths of kg, undo stack, hold tip, favorite bottle,
    //     last notification action). v4: Etapa 4 (7-day history, smart goal).
    // v5: 0.6.0 (30-day history in % and ml, lifetime total, best day, milestones).
    // v6: 1.1.0 (today's log replaces the undo stack, quick amounts, active days, pause).
    // v7: 1.2.0 (a sound per event replaces the "App sounds" switch).
    const SCHEMA_VERSION = 7;

    // Storage keys (never reuse or renumber). Keys 5-7, 13-19, 23, 26-27, 30-33, 40,
    // 42-43 and 47 are defined in Reminder (background / glance). 38 is reserved (dropped
    // before release); 21 (undo stack) is only read by the v6 migration and 20 (app sounds)
    // by the v7 migration, then deleted. Next free key: 48.
    const K_SCHEMA = 0;
    const K_TOTAL = 1;          // ml drunk on K_DAY
    const K_DAY = 2;            // local day number of K_TOTAL
    const K_GOAL = 3;           // daily goal, ml
    const K_WEIGHT = 4;         // v1-v2: kg; v3: tenths of kg
    const K_STREAK = Reminder.K_STREAK;             // streak ending at K_LAST_GOAL_DAY (5)
    const K_BEST = Reminder.K_BEST;                 // best streak (6)
    const K_LAST_GOAL_DAY = Reminder.K_LAST_GOAL_DAY; // last day with goal met, -1 = never (7)
    const K_VIBRATION = 8;      // Boolean
    const K_PREV_STREAK = 9;    // undo data for "Reset today" / Undo below the goal
    const K_PREV_LAST = 10;
    const K_PREV_BEST = 11;
    const K_GOAL_ANIM_DAY = 12; // v2: day the goal animation was shown, -1 = never
    const K_SOUNDS = 20;        // v2-v6: Boolean, app sounds; v7: migrated to K_TONE_*
    const K_UNDO = 21;          // v3-v5: Array<Number> of ml, today's last additions; v6: migrated to K_LOG
    const K_TIP_HOLD = 22;      // v3: Boolean, hold-START tip already seen
    const K_BOTTLE = Reminder.K_BOTTLE; // v3: favorite bottle, ml (23)
    const K_LAST_ACTION = 24;   // v3: reminder time (epoch s) of the last notification action used
    const K_HISTORY = 25;       // v4: Array<Number>[7]; v5: [30], % of goal of the days before K_DAY, -1 = none
    const K_SMART = Reminder.K_SMART;             // v4: Boolean, smart goal (26)
    const K_SMART_EXTRA = Reminder.K_SMART_EXTRA; // v4: ml added to K_DAY's goal (27)
    const K_SMART_LAST = 28;    // v4: start (epoch s) of the last workout counted, -1 = none
    const K_HIST_DAY = 29;      // v4 (0.4.2): day K_HISTORY was last rolled to; absent = -1
    const K_HIST_ML = 34;       // v5: Array<Number>[30], ml of the same days, -1 = unknown (migrated)
    const K_LIFETIME = 35;      // v5: ml of the days closed since 0.6.0 (today not included)
    const K_BEST_DAY_ML = 36;   // v5: best day total, ml; absent = none
    const K_BEST_DAY = 37;      // v5: day number of K_BEST_DAY_ML
    const K_MEDALS = 39;        // v5: milestone bits (WaterLogic.MEDAL_*), never cleared
    const K_QUICK = Reminder.K_QUICK;   // v6: quick amounts, ml (40); absent = default list
    const K_LOG = 41;           // v6: today's log (WaterLogic.logEntry), oldest first, <= 30
    const K_NOTIF_DAYS = Reminder.K_NOTIF_DAYS; // v6: active days mask (42); absent = all
    const K_PAUSE_DAY = Reminder.K_PAUSE_DAY;   // v6: day with reminders paused (43)
    // v7: sound id (WaterLogic.TONE_*) of each event; absent = build default.
    // Key = K_TONE_GOAL + WaterLogic.EV_*.
    const K_TONE_GOAL = 44;
    const K_TONE_BEST = 45;
    const K_TONE_MEDAL = 46;

    // Old weight range in whole kg (v1-v2).
    const OLD_WEIGHT_MIN = 30;
    const OLD_WEIGHT_MAX = 200;

    const DAY_MAX = Reminder.DAY_MAX;

    var total as Number = 0;
    var day as Number = -1;
    var goal as Number = WaterLogic.GOAL_DEFAULT;
    var weight as Number = WaterLogic.WEIGHT_DEFAULT;   // tenths of kg
    var weightSaved as Boolean = false;
    var streak as Number = 0;
    var best as Number = 0;
    var lastGoalDay as Number = -1;
    var vibration as Boolean = true;
    var prevStreak as Number = 0;
    var prevLast as Number = -1;
    var prevBest as Number = 0;
    var goalAnimDay as Number = -1;
    // Effective sound of each event (WaterLogic.EV_* index), already resolved; overwritten by load().
    var tones as Array<Number> = [WaterLogic.TONE_CLASSIC, WaterLogic.TONE_CLASSIC,
        WaterLogic.TONE_CLASSIC] as Array<Number>;
    var log as Array<Number> = [] as Array<Number>;   // today's entries (K_LOG)
    var tipSeen as Boolean = false;
    var bottle as Number = Reminder.BOTTLE_DEFAULT;
    var lastAction as Number = -1;
    var history as Array<Number> = [] as Array<Number>;
    var histMl as Array<Number> = [] as Array<Number>;
    var histDay as Number = -1;
    var lifetime as Number = 0;
    var bestDayMl as Number = -1;
    var bestDay as Number = -1;
    var medals as Number = 0;
    var pace as Boolean = true;
    var wrist as Boolean = false;   // 1.3.0: remind only on the wrist (K_WRIST, absent = off)
    var smart as Boolean = false;
    var smartExtra as Number = 0;
    var smartLast as Number = -1;
    var units as Number = Reminder.UNITS_AUTO;
    var notifOn as Boolean = true;
    var notifMode as Number = Reminder.MODE_STD;
    var notifStart as Number = Reminder.STD_START;
    var notifEnd as Number = Reminder.STD_END;
    var notifInterval as Number = Reminder.STD_INTERVAL;
    var daysMask as Number = Reminder.DAYS_ALL;
    var pauseDay as Number = -1;

    // Result of the last addWater: animation flags and total before it.
    var lastAnim as Number = 0;
    var lastBefore as Number = 0;
    var lastCrossed as Boolean = false;
    var lastMedalDays as Number = 0;    // streak milestone of the last addition (animation)

    // Local calendar day number for "now".
    function today() as Number {
        return Reminder.dayOf(Time.now());
    }

    // Absent or invalid -> safe default; a valid stored value is kept.
    function fillNum(key as Number, lo as Number, hi as Number, def as Number) as Void {
        var v = Application.Storage.getValue(key);
        if (!(v instanceof Number && v >= lo && v <= hi)) {
            Application.Storage.setValue(key, def);
        }
    }

    function fillBool(key as Number, def as Boolean) as Void {
        if (!(Application.Storage.getValue(key) instanceof Boolean)) {
            Application.Storage.setValue(key, def);
        }
    }

    // Brings storage to SCHEMA_VERSION without losing anything. Each step is
    // idempotent, so an interrupted migration is safely retried on the next start.
    // A newer schema (downgrade) is left untouched; values are still validated on read.
    function migrate() as Void {
        var ver = Application.Storage.getValue(K_SCHEMA);
        if (ver instanceof Number && ver >= SCHEMA_VERSION) {
            return;
        }
        var v = (ver instanceof Number) ? ver : 0;
        if (v < 2) {
            // v1 (or first run) -> v2: only new keys, with safe defaults.
            fillBool(Reminder.K_NOTIF_ON, true);
            fillNum(Reminder.K_NOTIF_MODE, Reminder.MODE_STD, Reminder.MODE_CUSTOM, Reminder.MODE_STD);
            fillNum(Reminder.K_NOTIF_START, 0, Reminder.TIME_LAST, Reminder.STD_START);
            fillNum(Reminder.K_NOTIF_END, 0, Reminder.TIME_LAST, Reminder.STD_END);
            fillNum(Reminder.K_NOTIF_INTERVAL, 30, 180, Reminder.STD_INTERVAL);
            if (Application.Storage.getValue(K_GOAL_ANIM_DAY) == null) {
                // Goal already met today under v1: do not celebrate it again.
                var d = Reminder.readNum(K_DAY, 0, DAY_MAX, -1);
                var lg = Reminder.readNum(K_LAST_GOAL_DAY, -1, DAY_MAX, -1);
                Application.Storage.setValue(K_GOAL_ANIM_DAY, (d >= 0 && lg == d) ? d : -1);
            }
            // K_LAST_LOG / K_LAST_REMIND stay absent (= never) until first use.
        }
        // v2 -> v3. Weight kg -> tenths of kg: the old range (30-200) and the new one
        // (300-2000) do not overlap, so a retry never converts twice.
        var w = Application.Storage.getValue(K_WEIGHT);
        if (w instanceof Number && w >= OLD_WEIGHT_MIN && w <= OLD_WEIGHT_MAX) {
            Application.Storage.setValue(K_WEIGHT, w * 10);
        }
        fillBool(K_TIP_HOLD, false);    // existing users also see the tip once
        fillNum(K_BOTTLE, Reminder.BOTTLE_MIN, Reminder.BOTTLE_MAX, Reminder.BOTTLE_DEFAULT);
        // K_UNDO / K_LAST_ACTION stay absent (= empty / none) until first use.
        // v3 -> v4: smart goal off; history with no data yet (nothing is invented).
        fillBool(K_SMART, false);
        var h = Application.Storage.getValue(K_HISTORY);
        if (!(h instanceof Array)) {
            Application.Storage.setValue(K_HISTORY,
                WaterLogic.cleanHistory(null, WaterLogic.PCT_MAX) as Array<Application.Storage.ValueType>);
        }
        // K_SMART_EXTRA / K_SMART_LAST stay absent (= 0 / none) until first use.
        // v4 -> v5. 7-day history -> 30 days (older days -1); ml unknown for migrated days.
        // Idempotent: a 30-day history is kept as is; existing keys are never overwritten.
        h = WaterLogic.cleanHistory(Application.Storage.getValue(K_HISTORY), WaterLogic.PCT_MAX);
        Application.Storage.setValue(K_HISTORY, h as Array<Application.Storage.ValueType>);
        if (!(Application.Storage.getValue(K_HIST_ML) instanceof Array)) {
            Application.Storage.setValue(K_HIST_ML,
                WaterLogic.cleanHistory(null, WaterLogic.TOTAL_MAX) as Array<Application.Storage.ValueType>);
        }
        fillNum(K_LIFETIME, 0, WaterLogic.LIFE_MAX, 0);     // 100 L count from 0.6.0 on
        // Streak milestones already earned light up without animation (OR: never clears).
        var m = Reminder.readNum(K_MEDALS, 0, WaterLogic.MEDAL_ALL, 0);
        Application.Storage.setValue(K_MEDALS,
            m | WaterLogic.medalBits(Reminder.readNum(K_BEST, 0, WaterLogic.STREAK_MAX, 0), 0));
        // K_BEST_DAY_ML / K_BEST_DAY / K_NIGHT_DAY / K_REG_AT / K_PACE stay absent until first use.
        // v5 -> v6. Undo stack -> today's log with unknown times (they belong to K_DAY,
        // like the stack; the rollover empties both). The old key goes only after the new
        // one is written; an existing log is never overwritten (idempotent).
        if (!(Application.Storage.getValue(K_LOG) instanceof Array)) {
            var lg = WaterLogic.logFromUndo(Application.Storage.getValue(K_UNDO),
                Reminder.readNum(K_TOTAL, 0, WaterLogic.TOTAL_MAX, 0));
            Application.Storage.setValue(K_LOG, lg as Array<Application.Storage.ValueType>);
        }
        Application.Storage.deleteValue(K_UNDO);
        // K_QUICK / K_NOTIF_DAYS / K_PAUSE_DAY stay absent (= default list / all days / none).
        // v6 -> v7. "App sounds" off -> "No sound" for the three events; on or absent ->
        // the three keys stay absent (build default). A sound already chosen is never
        // overwritten; the old key goes only after the new ones are written (idempotent).
        var snd = Application.Storage.getValue(K_SOUNDS);
        if (snd instanceof Boolean && !snd) {
            for (var i = WaterLogic.EV_GOAL; i <= WaterLogic.EV_MEDAL; i++) {
                if (Application.Storage.getValue(K_TONE_GOAL + i) == null) {
                    Application.Storage.setValue(K_TONE_GOAL + i, WaterLogic.TONE_NONE);
                }
            }
        }
        Application.Storage.deleteValue(K_SOUNDS);
        Application.Storage.setValue(K_SCHEMA, SCHEMA_VERSION);
    }

    function load() as Void {
        try {
            migrate();
        } catch (e) {
            // Storage write failed (e.g. full): go on with validated values in memory;
            // the migration is retried on the next start.
        }
        total = Reminder.readNum(K_TOTAL, 0, WaterLogic.TOTAL_MAX, 0);
        day = Reminder.readNum(K_DAY, 0, DAY_MAX, -1);
        goal = Reminder.readNum(K_GOAL, WaterLogic.GOAL_MIN, WaterLogic.GOAL_MAX, WaterLogic.GOAL_DEFAULT);
        var w = Reminder.readNum(K_WEIGHT, WaterLogic.WEIGHT_MIN, WaterLogic.WEIGHT_MAX, -1);
        weightSaved = (w >= 0);
        weight = weightSaved ? w : WaterLogic.WEIGHT_DEFAULT;
        streak = Reminder.readNum(K_STREAK, 0, WaterLogic.STREAK_MAX, 0);
        best = Reminder.readNum(K_BEST, 0, WaterLogic.STREAK_MAX, 0);
        if (best < streak) {
            best = streak;
        }
        lastGoalDay = Reminder.readNum(K_LAST_GOAL_DAY, -1, DAY_MAX, -1);
        if (lastGoalDay > today() + 1) {
            lastGoalDay = -1;   // invalid future date: the streak restarts (memory only)
        }
        prevStreak = Reminder.readNum(K_PREV_STREAK, 0, WaterLogic.STREAK_MAX, 0);
        prevLast = Reminder.readNum(K_PREV_LAST, -1, DAY_MAX, -1);
        prevBest = Reminder.readNum(K_PREV_BEST, 0, WaterLogic.STREAK_MAX, 0);
        vibration = Reminder.readBool(K_VIBRATION, true);
        goalAnimDay = Reminder.readNum(K_GOAL_ANIM_DAY, -1, DAY_MAX, -1);
        var snd = Application.Storage.getValue(K_SOUNDS);   // still there only if migrate() failed
        var off = (snd instanceof Boolean) && !snd;
        for (var i = WaterLogic.EV_GOAL; i <= WaterLogic.EV_MEDAL; i++) {
            var raw = Application.Storage.getValue(K_TONE_GOAL + i);
            var t = WaterLogic.toneResolve(raw, i, Caps.CUSTOM_TONES, Caps.SOUND_DEFAULT_ON, off);
            tones[i] = t;
            if (raw != null && !(raw instanceof Number && raw == t)) {
                // Present but invalid: written back as the build default. Absent stays
                // absent, so the default is never frozen.
                try {
                    Application.Storage.setValue(K_TONE_GOAL + i, t);
                } catch (e) {
                }
            }
        }
        var rawLog = Application.Storage.getValue(K_LOG);
        log = WaterLogic.cleanLog(rawLog, total);
        if (rawLog instanceof Array && rawLog.size() != log.size()) {
            try {
                saveLog();      // corrected log written back now (audit M4)
            } catch (e) {
            }
        }
        tipSeen = Reminder.readBool(K_TIP_HOLD, false);
        bottle = Reminder.bottle();
        lastAction = Reminder.readNum(K_LAST_ACTION, 0, DAY_MAX, -1);
        history = WaterLogic.cleanHistory(Application.Storage.getValue(K_HISTORY), WaterLogic.PCT_MAX);
        histMl = WaterLogic.cleanHistory(Application.Storage.getValue(K_HIST_ML), WaterLogic.TOTAL_MAX);
        histDay = Reminder.readNum(K_HIST_DAY, 0, DAY_MAX, -1);
        lifetime = Reminder.readNum(K_LIFETIME, 0, WaterLogic.LIFE_MAX, 0);
        bestDayMl = Reminder.readNum(K_BEST_DAY_ML, 1, WaterLogic.TOTAL_MAX, -1);
        bestDay = Reminder.readNum(K_BEST_DAY, 0, DAY_MAX, -1);
        if (bestDayMl < 0 || bestDay < 0 || bestDay > today()) {   // a future date is invalid (M2)
            bestDayMl = -1;
            bestDay = -1;
        }
        medals = Reminder.readNum(K_MEDALS, 0, WaterLogic.MEDAL_ALL, 0);
        pace = Reminder.readBool(Reminder.K_PACE, true);
        wrist = Reminder.readBool(Reminder.K_WRIST, false);
        smart = Reminder.readBool(K_SMART, false);
        smartExtra = Reminder.readNum(K_SMART_EXTRA, 0, WaterLogic.SMART_MAX, 0);
        smartLast = Reminder.readNum(K_SMART_LAST, 0, DAY_MAX, -1);
        units = Reminder.readNum(Reminder.K_UNITS, Reminder.UNITS_AUTO, Reminder.UNITS_IMPERIAL, Reminder.UNITS_AUTO);
        notifOn = Reminder.readBool(Reminder.K_NOTIF_ON, true);
        notifMode = Reminder.readNum(Reminder.K_NOTIF_MODE, Reminder.MODE_STD, Reminder.MODE_CUSTOM, Reminder.MODE_STD);
        notifStart = Reminder.readNum(Reminder.K_NOTIF_START, 0, Reminder.TIME_LAST, -1);
        notifEnd = Reminder.readNum(Reminder.K_NOTIF_END, 0, Reminder.TIME_LAST, -1);
        notifInterval = Reminder.readNum(Reminder.K_NOTIF_INTERVAL, 30, 180, -1);
        daysMask = Reminder.daysMask();
        pauseDay = Reminder.pauseDay();
        if (notifMode == Reminder.MODE_CUSTOM) {
            // One rule for the window in effect: the same as the background and the glance.
            var sch = Reminder.schedule();
            notifStart = sch[0];
            notifEnd = sch[1];
            notifInterval = sch[2];
        } else {
            // Standard mode: the stored custom values only show in the Schedule submenu.
            if (!Reminder.isValidTime(notifStart) || !Reminder.isValidTime(notifEnd)
                    || notifEnd < notifStart + Reminder.TIME_STEP) {
                notifStart = Reminder.STD_START;
                notifEnd = Reminder.STD_END;
            }
            if (!Reminder.isValidInterval(notifInterval)) {
                notifInterval = Reminder.STD_INTERVAL;
            }
        }
        try {
            refreshDay();
        } catch (e) {
            // Storage write failed: memory already holds the new day; retried on the next check.
        }
    }

    // Day rollover: compares the stored day with today's local date.
    // Works no matter how many days the app stayed closed. Returns true if the day turned.
    // An invalid/absent K_DAY (day < 0) also resets the total on purpose: a total
    // without a trustworthy day cannot be attributed to today (audit B3, decided).
    function refreshDay() as Boolean {
        var t = today();
        if (day >= 0 && !WaterLogic.isNewDay(day, t)) {
            return false;
        }
        // History is written only here (foreground), including days the app was not opened.
        // Idempotent by day number: an interrupted rollover never rolls the same day
        // twice (K_HIST_DAY first; at worst one day is lost, never duplicated).
        // The totals of the closed day (lifetime, best day) are counted
        // under the same guard, so they are never counted twice either.
        if (WaterLogic.shouldRoll(histDay, t)) {
            var pct = WaterLogic.percent(total, dayGoal());
            history = WaterLogic.rollHistory(history, day, pct, t, WaterLogic.PCT_MAX);
            histMl = WaterLogic.rollHistory(histMl, day, total, t, WaterLogic.TOTAL_MAX);
            histDay = t;
            Application.Storage.setValue(K_HIST_DAY, histDay);
            Application.Storage.setValue(K_HISTORY, history as Array<Application.Storage.ValueType>);
            Application.Storage.setValue(K_HIST_ML, histMl as Array<Application.Storage.ValueType>);
            if (day >= 0 && day < t && total > 0) {
                lifetime = WaterLogic.clamp(lifetime + total, 0, WaterLogic.LIFE_MAX);
                Application.Storage.setValue(K_LIFETIME, lifetime);
                if (total > bestDayMl) {
                    bestDayMl = total;
                    bestDay = day;
                    Application.Storage.setValue(K_BEST_DAY, bestDay);
                    Application.Storage.setValue(K_BEST_DAY_ML, bestDayMl);
                }
            }
        }
        day = t;
        total = 0;
        log = [] as Array<Number>;
        smartExtra = 0;
        // K_TOTAL before K_DAY: the background never sees today's day with yesterday's total.
        Application.Storage.setValue(K_TOTAL, total);
        saveLog();
        Application.Storage.setValue(K_SMART_EXTRA, smartExtra);
        Application.Storage.setValue(K_DAY, day);
        publish();
        return true;
    }

    // Watch face complication: today's progress (0.6.0).
    function publish() as Void {
        Publish.update(total, dayGoal());
    }

    // Lifetime total including today (statistics, 100 L milestone).
    function lifetimeNow() as Number {
        return WaterLogic.clamp(lifetime + total, 0, WaterLogic.LIFE_MAX);
    }

    // Best day so far including today: [ml, day], ml <= 0 = none. Same rule as the
    // rollover (strictly more): a tie keeps the older date (review B2).
    function bestDayNow() as [Number, Number] {
        if (total > 0 && total > bestDayMl) {
            return [total, day];
        }
        return [bestDayMl, bestDay];
    }

    // Lights the milestones reached (definitive: never cleared). Returns the new bits.
    function checkMedals() as Number {
        var nb = WaterLogic.medalBits(best, lifetimeNow()) & ~medals;
        if (nb != 0) {
            medals |= nb;
            Application.Storage.setValue(K_MEDALS, medals);
        }
        return nb;
    }

    function saveLog() as Void {
        Application.Storage.setValue(K_LOG, log as Array<Application.Storage.ValueType>);
    }

    // Part of today's total not in the log ("Earlier"): entries beyond 30, or a log lost
    // by an interrupted write. Never negative.
    function before() as Number {
        var b = total - WaterLogic.logSum(log);
        return b > 0 ? b : 0;
    }

    // Newest entry of today's log, -1 = none. No date check here: callers that show it
    // run refreshDay first (TodayLog.summary); deleteEntry checks the day itself.
    function lastEntry() as Number {
        var n = log.size();
        return (n > 0) ? log[n - 1] : -1;
    }

    // Local minute of the day now.
    function minuteNow() as Number {
        var ct = System.getClockTime();
        return ct.hour * 60 + ct.min;
    }

    // Goal in effect today: base goal + smart goal extra (only while the setting is on).
    function dayGoal() as Number {
        return smart ? goal + smartExtra : goal;
    }

    function currentStreak() as Number {
        return WaterLogic.currentStreak(today(), streak, lastGoalDay);
    }

    // Counts today's goal for the streak once, keeping undo data.
    // Returns true if it was counted now.
    function evaluateGoal() as Boolean {
        if (total < dayGoal() || lastGoalDay == day) {
            return false;
        }
        prevStreak = streak;
        prevLast = lastGoalDay;
        prevBest = best;
        streak = WaterLogic.streakAfterGoal(day, streak, lastGoalDay);
        lastGoalDay = day;
        if (streak > best) {
            best = streak;
        }
        Application.Storage.setValue(K_PREV_STREAK, prevStreak);
        Application.Storage.setValue(K_PREV_LAST, prevLast);
        Application.Storage.setValue(K_PREV_BEST, prevBest);
        Application.Storage.setValue(K_STREAK, streak);
        Application.Storage.setValue(K_LAST_GOAL_DAY, lastGoalDay);
        Application.Storage.setValue(K_BEST, best);
        return true;
    }

    // Today's goal no longer met (Reset today, Undo): the streak goes back to
    // what it was before today was counted.
    function uncountToday() as Void {
        if (lastGoalDay == day && total < dayGoal()) {
            streak = prevStreak;
            lastGoalDay = prevLast;
            best = prevBest;
            Application.Storage.setValue(K_STREAK, streak);
            Application.Storage.setValue(K_LAST_GOAL_DAY, lastGoalDay);
            Application.Storage.setValue(K_BEST, best);
        }
    }

    // Adds ml to today, no cap at the goal (only TOTAL_MAX). Returns the ml really added.
    // Sets lastAnim / lastCrossed / lastBefore for the caller.
    function addWater(ml as Number) as Number {
        refreshDay();
        lastAnim = 0;
        lastCrossed = false;
        lastBefore = total;
        var add = WaterLogic.addable(total, ml);
        if (add <= 0) {
            return 0;
        }
        total += add;
        log = WaterLogic.pushLog(log, WaterLogic.logEntry(minuteNow(), add));
        Application.Storage.setValue(K_TOTAL, total);
        saveLog();
        Application.Storage.setValue(Reminder.K_LAST_LOG, Time.now().value());
        setTipSeen();
        var g = dayGoal();
        lastCrossed = (lastBefore < g && total >= g);
        var oldBest = best;
        evaluateGoal();
        // Milestone bits are written before the animation: closing the app mid-way never replays it.
        var nb = checkMedals();
        lastMedalDays = WaterLogic.medalDays(nb);
        lastAnim = WaterLogic.animFlags(lastCrossed, goalAnimDay == day, oldBest, best, nb);
        if ((lastAnim & WaterLogic.ANIM_GOAL) != 0) {
            goalAnimDay = day;
            Application.Storage.setValue(K_GOAL_ANIM_DAY, goalAnimDay);
        }
        publish();
        return add;
    }

    // Deletes one entry of today's log (spec 12). Returns the ml removed; 0 if the day
    // turned or the entry is gone (nothing changes). Medals never go out; the goal
    // animation day is kept: crossing again today does not replay it.
    function deleteEntry(e as Number) as Number {
        if (e < 0 || refreshDay()) {
            return 0;
        }
        var i = WaterLogic.logFind(log, e);
        if (i < 0) {
            return 0;
        }
        var ml = WaterLogic.logMl(e);
        log = log.slice(0, i).addAll(log.slice(i + 1, null));
        total -= ml;
        if (total < 0) {
            total = 0;
        }
        // Log before total: an interruption can turn an entry into "Earlier", never
        // delete it twice.
        saveLog();
        Application.Storage.setValue(K_TOTAL, total);
        // Last log = newest entry left with a known time (reminders, "logged recently");
        // none with a time: cleared, so a deleted sip never silences a reminder (audit M1).
        var last = -1;
        for (var j = log.size() - 1; j >= 0 && last < 0; j--) {
            var m = WaterLogic.logMin(log[j]);
            if (m < WaterLogic.LOG_UNKNOWN) {
                last = Time.today().value() + m * 60;
            }
        }
        if (last >= 0) {
            Application.Storage.setValue(Reminder.K_LAST_LOG, last);
        } else {
            Application.Storage.deleteValue(Reminder.K_LAST_LOG);
        }
        uncountToday();
        publish();
        return ml;
    }

    // Quick undo (4 s notice): deletes the newest entry. Returns the ml removed (0 = nothing).
    function undoLast() as Number {
        return deleteEntry(lastEntry());
    }

    // Total = 0; undoes today's streak count if there was one.
    // The goal animation day is kept: crossing again today does not replay it.
    function resetToday() as Void {
        refreshDay();
        total = 0;
        log = [] as Array<Number>;
        Application.Storage.setValue(K_TOTAL, total);
        saveLog();
        uncountToday();
        publish();
    }

    function setGoal(ml as Number) as Void {
        refreshDay();
        goal = WaterLogic.clamp(ml, WaterLogic.GOAL_MIN, WaterLogic.GOAL_MAX);
        Application.Storage.setValue(K_GOAL, goal);
        evaluateGoal();
        checkMedals();      // a lower goal may complete a milestone (lit without animation)
        publish();
    }

    // Tenths of kg.
    function setWeight(dkg as Number) as Void {
        weight = WaterLogic.clamp(dkg, WaterLogic.WEIGHT_MIN, WaterLogic.WEIGHT_MAX);
        weightSaved = true;
        Application.Storage.setValue(K_WEIGHT, weight);
    }

    function setBottle(ml as Number) as Void {
        bottle = WaterLogic.clamp(ml, Reminder.BOTTLE_MIN, Reminder.BOTTLE_MAX);
        Application.Storage.setValue(K_BOTTLE, bottle);
    }

    // Hold-START tip: gone after the first addition or when leaving the app.
    function setTipSeen() as Void {
        if (!tipSeen) {
            tipSeen = true;
            Application.Storage.setValue(K_TIP_HOLD, true);
        }
    }

    // Notification action (spec 09): adds the ml shown on the button (carried in the
    // payload) at most once per notification and only on its day. Returns the ml added.
    function takeAction(data as Object?) as Number {
        var act = WaterLogic.actionId(data, today(), lastAction);
        if (act == null) {
            return 0;
        }
        lastAction = act[0];
        Application.Storage.setValue(K_LAST_ACTION, lastAction);
        return addWater(act[1]);
    }

    // Smart goal setting. Turning it on counts today's workouts right away.
    function setSmart(on as Boolean) as Void {
        smart = on;
        Application.Storage.setValue(K_SMART, on);
        applySmart();
        evaluateGoal();     // a lower goal may already be met (audit I6)
        checkMedals();
        publish();
    }

    // Smart goal (Etapa 4), on app open: today's workouts not counted yet add
    // +500 ml/h to today's goal (<= +1500 ml). The base goal never changes.
    // Raising the goal never undoes a streak already counted today.
    function applySmart() as Void {
        if (!smart) {
            return;
        }
        refreshDay();
        var now = Time.now().value();
        var dayStart = Time.today().value();
        // A last start in the future (corrupted, clock was ahead) is invalid: recount
        // the day from zero instead of freezing the smart goal (audit B3).
        if (smartLast > now + Workouts.FUTURE_SLACK) {
            smartLast = -1;
            smartExtra = 0;
        }
        var plan = WaterLogic.smartPlan(Workouts.since(dayStart, now), dayStart, now, smartLast, smartExtra);
        if (plan[1] != smartLast || plan[0] != smartExtra) {
            smartExtra = plan[0];
            smartLast = plan[1];
            // Last start before extra: an interruption loses a workout, never counts one twice (B1).
            Application.Storage.setValue(K_SMART_LAST, smartLast);
            Application.Storage.setValue(K_SMART_EXTRA, smartExtra);
            publish();      // today's goal changed (review B1)
        }
    }

    // Display units (0.5.0). Only the choice is stored: no saved value is converted.
    function setUnits(choice as Number) as Void {
        if (choice < Reminder.UNITS_AUTO || choice > Reminder.UNITS_IMPERIAL || choice == units) {
            return;
        }
        units = choice;
        Application.Storage.setValue(Reminder.K_UNITS, choice);
        Units.init();
    }

    function setVibration(on as Boolean) as Void {
        vibration = on;
        Application.Storage.setValue(K_VIBRATION, on);
    }

    // Sound of an event (spec 14): written only when it changes the effective one.
    function setTone(event as Number, tone as Number) as Void {
        if (event < WaterLogic.EV_GOAL || event > WaterLogic.EV_MEDAL || tone == tones[event]
                || WaterLogic.toneList(Caps.CUSTOM_TONES).indexOf(tone) < 0) {
            return;
        }
        tones[event] = tone;
        Application.Storage.setValue(K_TONE_GOAL + event, tone);
    }

    // Pace mode (0.6.0): normal reminders only when behind. Read by the background.
    function setPace(on as Boolean) as Void {
        pace = on;
        Application.Storage.setValue(Reminder.K_PACE, on);
    }

    // "On wrist only" (1.3.0): written only here, read by the background.
    function setWrist(on as Boolean) as Void {
        wrist = on;
        Application.Storage.setValue(Reminder.K_WRIST, on);
    }

    // ---- Reminders ----

    function setNotifOn(on as Boolean) as Void {
        if (on && !notifOn) {
            setPause(false);    // turning reminders back on means wanting them (spec 09)
        }
        notifOn = on;
        Application.Storage.setValue(Reminder.K_NOTIF_ON, on);
        syncReminder();
    }

    // "Pause today" (1.1.0): only today; ends by itself at midnight (other day number).
    function paused() as Boolean {
        return pauseDay >= 0 && pauseDay == today();
    }

    function setPause(on as Boolean) as Void {
        if (on) {
            pauseDay = today();
            Application.Storage.setValue(K_PAUSE_DAY, pauseDay);
        } else {
            pauseDay = -1;
            Application.Storage.deleteValue(K_PAUSE_DAY);
        }
    }

    // Today is an active day of the week (independent of the pause).
    function todayActive() as Boolean {
        return Reminder.dayActive(daysMask, -1, today());
    }

    // Active days (bit 0 = Sunday). Never empty: 0 or invalid is refused.
    function setDays(mask as Number) as Boolean {
        if (mask <= 0 || mask > Reminder.DAYS_ALL) {
            return false;
        }
        daysMask = mask;
        Application.Storage.setValue(K_NOTIF_DAYS, mask);
        return true;
    }

    // ---- Quick amounts (spec 13) ----

    function imperial() as Boolean {
        return Reminder.imperialFor(units);
    }

    // Quick amounts in effect, ml ascending (custom list, or the default of the unit).
    function quick() as Array<Number> {
        return Reminder.quick(imperial());
    }

    function quickCustom() as Boolean {
        return Reminder.cleanQuick(Application.Storage.getValue(K_QUICK)).size() > 0;
    }

    // Replaces oldMl (-1 = add) with newMl in the list in effect and saves it in ml,
    // ascending, without repeats. A full list (6) does not grow.
    function setQuick(oldMl as Number, newMl as Number) as Void {
        var cur = quick();
        if (oldMl < 0 && cur.size() >= Reminder.QUICK_N) {
            return;
        }
        var out = [] as Array<Number>;
        for (var i = 0; i < cur.size(); i++) {
            if (cur[i] != oldMl) {
                out.add(cur[i]);
            }
        }
        out.add(newMl);
        saveQuick(out);
    }

    // Removes ml from the list; at least one value always stays (small cup).
    function removeQuick(ml as Number) as Void {
        var cur = quick();
        if (cur.size() < 2) {
            return;
        }
        cur = cur.slice(0, null);
        cur.remove(ml);
        saveQuick(cur);
    }

    function saveQuick(list as Array<Number>) as Void {
        var c = Reminder.cleanQuick(list);
        if (c.size() > 0) {
            Application.Storage.setValue(K_QUICK, c as Array<Application.Storage.ValueType>);
        }
    }

    // "Use default": deletes the key, the default list of the unit in effect returns.
    function resetQuick() as Void {
        Application.Storage.deleteValue(K_QUICK);
    }

    function setNotifMode(mode as Number) as Void {
        notifMode = (mode == Reminder.MODE_CUSTOM) ? Reminder.MODE_CUSTOM : Reminder.MODE_STD;
        Application.Storage.setValue(Reminder.K_NOTIF_MODE, notifMode);
        syncReminder();
    }

    // Schedule in effect (standard mode = 8:00-22:00 / 60 min), shown in the menu.
    function effStart() as Number {
        return (notifMode == Reminder.MODE_CUSTOM) ? notifStart : Reminder.STD_START;
    }

    function effEnd() as Number {
        return (notifMode == Reminder.MODE_CUSTOM) ? notifEnd : Reminder.STD_END;
    }

    // Editing Start / End / Interval switches to Custom (beta review). Coming from the
    // standard mode, the custom values start from what was shown (the standard ones).
    function customize() as Void {
        if (notifMode == Reminder.MODE_CUSTOM) {
            return;
        }
        notifStart = Reminder.STD_START;
        notifEnd = Reminder.STD_END;
        notifInterval = Reminder.STD_INTERVAL;
        Application.Storage.setValue(Reminder.K_NOTIF_START, notifStart);
        Application.Storage.setValue(Reminder.K_NOTIF_END, notifEnd);
        Application.Storage.setValue(Reminder.K_NOTIF_INTERVAL, notifInterval);
        notifMode = Reminder.MODE_CUSTOM;
        Application.Storage.setValue(Reminder.K_NOTIF_MODE, notifMode);
    }

    // Start in [0:00, end - 30 min]; step 30.
    function setNotifStart(m as Number) as Void {
        customize();
        if (Reminder.isValidTime(m) && m <= notifEnd - Reminder.TIME_STEP) {
            notifStart = m;
            Application.Storage.setValue(Reminder.K_NOTIF_START, m);
        }
        syncReminder();
    }

    // End in [start + 30 min, 23:30]; step 30.
    function setNotifEnd(m as Number) as Void {
        customize();
        if (Reminder.isValidTime(m) && m >= notifStart + Reminder.TIME_STEP) {
            notifEnd = m;
            Application.Storage.setValue(Reminder.K_NOTIF_END, m);
        }
        syncReminder();
    }

    function setNotifInterval(m as Number) as Void {
        if (Reminder.isValidInterval(m)) {
            customize();
            notifInterval = m;
            Application.Storage.setValue(Reminder.K_NOTIF_INTERVAL, m);
            syncReminder();
        }
    }

    // Interval in effect (standard mode = 60 min).
    function intervalMin() as Number {
        return (notifMode == Reminder.MODE_CUSTOM) ? notifInterval : Reminder.STD_INTERVAL;
    }

    // Keeps the single recurring temporal event in line with the settings.
    // Re-registers only when on/off or the interval changed.
    function syncReminder() as Void {
        if (!(Toybox has :Background)) {
            return;
        }
        try {
            var cur = Background.getTemporalEventRegisteredTime();
            if (notifOn) {
                var sec = intervalMin() * 60;
                // Registration time is kept for the glance "next reminder" (0.6.0); an event
                // registered before 0.6.0 has none and is registered again once.
                // A registration time in the future (clock moved back) is invalid too (M3).
                var now = Time.now().value();
                var reg = Reminder.readNum(Reminder.K_REG_AT, 0, DAY_MAX, -1);
                if (!(cur instanceof Time.Duration) || cur.value() != sec || reg < 0 || reg > now) {
                    Background.registerForTemporalEvent(new Time.Duration(sec));
                    Application.Storage.setValue(Reminder.K_REG_AT, now);
                }
            } else if (cur != null) {
                Background.deleteTemporalEvent();
            }
        } catch (e) {
            // Registration refused (e.g. too soon after the last event): retried on next start/change.
        }
        // Post-workout question (Etapa 4): only while reminders are on.
        try {
            if (Background has :registerForActivityCompletedEvent) {
                var reg = (Background has :getActivityCompletedEventRegistered)
                    && Background.getActivityCompletedEventRegistered();
                if (notifOn && !reg) {
                    Background.registerForActivityCompletedEvent();
                } else if (!notifOn && reg) {
                    Background.deleteActivityCompletedEvent();
                }
            }
        } catch (e) {
        }
    }
}
