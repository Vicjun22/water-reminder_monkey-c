import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.Time;

// Persistent data (Application.Storage) with schema version, migration and validation.
// Values are cached in memory; every write goes straight to Storage.
module Store {

    // v1: Etapa 1. v2: Etapa 2 (reminders, goal animation day, app sounds, last log).
    // v3: Etapa 3 (weight in tenths of kg, undo stack, hold tip, favorite bottle,
    //     last notification action). v4: Etapa 4 (7-day history, smart goal).
    const SCHEMA_VERSION = 4;

    // Storage keys (never reuse or renumber). 13-19 and 23 live in Reminder (background).
    const K_SCHEMA = 0;
    const K_TOTAL = 1;          // ml drunk on K_DAY
    const K_DAY = 2;            // local day number of K_TOTAL
    const K_GOAL = 3;           // daily goal, ml
    const K_WEIGHT = 4;         // v1-v2: kg; v3: tenths of kg
    const K_STREAK = 5;         // streak ending at K_LAST_GOAL_DAY
    const K_BEST = 6;           // best streak
    const K_LAST_GOAL_DAY = 7;  // last day number with goal met, -1 = never
    const K_VIBRATION = 8;      // Boolean
    const K_PREV_STREAK = 9;    // undo data for "Reset today" / Undo below the goal
    const K_PREV_LAST = 10;
    const K_PREV_BEST = 11;
    const K_GOAL_ANIM_DAY = 12; // v2: day the goal animation was shown, -1 = never
    const K_SOUNDS = 20;        // v2: Boolean, app sounds (only used where Caps.SOUNDS)
    const K_UNDO = 21;          // v3: Array<Number> of ml, today's last additions (<= 5)
    const K_TIP_HOLD = 22;      // v3: Boolean, hold-START tip already seen
    const K_BOTTLE = Reminder.K_BOTTLE; // v3: favorite bottle, ml (23)
    const K_LAST_ACTION = 24;   // v3: reminder time (epoch s) of the last notification action used
    const K_HISTORY = 25;       // v4: Array<Number>[7], % of goal of the 7 days before K_DAY, -1 = none
    const K_SMART = Reminder.K_SMART;             // v4: Boolean, smart goal (26)
    const K_SMART_EXTRA = Reminder.K_SMART_EXTRA; // v4: ml added to K_DAY's goal (27)
    const K_HIST_DAY = 29;      // v4 (0.4.2): day K_HISTORY was last rolled to; absent = -1
    const K_SMART_LAST = 28;    // v4: start (epoch s) of the last workout counted, -1 = none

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
    var sounds as Boolean = true;
    var undo as Array<Number> = [] as Array<Number>;
    var tipSeen as Boolean = false;
    var bottle as Number = Reminder.BOTTLE_DEFAULT;
    var lastAction as Number = -1;
    var history as Array<Number> = [] as Array<Number>;
    var histDay as Number = -1;
    var smart as Boolean = false;
    var smartExtra as Number = 0;
    var smartLast as Number = -1;
    var units as Number = Reminder.UNITS_AUTO;
    var notifOn as Boolean = true;
    var notifMode as Number = Reminder.MODE_STD;
    var notifStart as Number = Reminder.STD_START;
    var notifEnd as Number = Reminder.STD_END;
    var notifInterval as Number = Reminder.STD_INTERVAL;

    // Result of the last addWater: animation flags and total before it.
    var lastAnim as Number = 0;
    var lastBefore as Number = 0;
    var lastCrossed as Boolean = false;

    // Local calendar day number for "now".
    function today() as Number {
        return Reminder.dayOf(Time.now());
    }

    function readNum(key as Number, lo as Number, hi as Number, def as Number) as Number {
        return Reminder.readNum(key, lo, hi, def);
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
            fillBool(K_SOUNDS, true);
            if (Application.Storage.getValue(K_GOAL_ANIM_DAY) == null) {
                // Goal already met today under v1: do not celebrate it again.
                var d = readNum(K_DAY, 0, DAY_MAX, -1);
                var lg = readNum(K_LAST_GOAL_DAY, -1, DAY_MAX, -1);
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
                WaterLogic.cleanHistory(null) as Array<Application.Storage.ValueType>);
        }
        // K_SMART_EXTRA / K_SMART_LAST stay absent (= 0 / none) until first use.
        Application.Storage.setValue(K_SCHEMA, SCHEMA_VERSION);
    }

    function load() as Void {
        try {
            migrate();
        } catch (e) {
            // Storage write failed (e.g. full): go on with validated values in memory;
            // the migration is retried on the next start.
        }
        total = readNum(K_TOTAL, 0, WaterLogic.TOTAL_MAX, 0);
        day = readNum(K_DAY, 0, DAY_MAX, -1);
        goal = readNum(K_GOAL, WaterLogic.GOAL_MIN, WaterLogic.GOAL_MAX, WaterLogic.GOAL_DEFAULT);
        var w = readNum(K_WEIGHT, WaterLogic.WEIGHT_MIN, WaterLogic.WEIGHT_MAX, -1);
        weightSaved = (w >= 0);
        weight = weightSaved ? w : WaterLogic.WEIGHT_DEFAULT;
        streak = readNum(K_STREAK, 0, WaterLogic.STREAK_MAX, 0);
        best = readNum(K_BEST, 0, WaterLogic.STREAK_MAX, 0);
        if (best < streak) {
            best = streak;
        }
        lastGoalDay = readNum(K_LAST_GOAL_DAY, -1, DAY_MAX, -1);
        if (lastGoalDay > today() + 1) {
            lastGoalDay = -1;   // invalid future date: the streak restarts (memory only)
        }
        prevStreak = readNum(K_PREV_STREAK, 0, WaterLogic.STREAK_MAX, 0);
        prevLast = readNum(K_PREV_LAST, -1, DAY_MAX, -1);
        prevBest = readNum(K_PREV_BEST, 0, WaterLogic.STREAK_MAX, 0);
        vibration = Reminder.readBool(K_VIBRATION, true);
        goalAnimDay = readNum(K_GOAL_ANIM_DAY, -1, DAY_MAX, -1);
        sounds = Reminder.readBool(K_SOUNDS, true);
        undo = WaterLogic.cleanUndo(Application.Storage.getValue(K_UNDO), total);
        tipSeen = Reminder.readBool(K_TIP_HOLD, false);
        bottle = Reminder.bottle();
        lastAction = readNum(K_LAST_ACTION, 0, DAY_MAX, -1);
        history = WaterLogic.cleanHistory(Application.Storage.getValue(K_HISTORY));
        histDay = readNum(K_HIST_DAY, 0, DAY_MAX, -1);
        smart = Reminder.readBool(K_SMART, false);
        smartExtra = readNum(K_SMART_EXTRA, 0, WaterLogic.SMART_MAX, 0);
        smartLast = readNum(K_SMART_LAST, 0, DAY_MAX, -1);
        units = readNum(Reminder.K_UNITS, Reminder.UNITS_AUTO, Reminder.UNITS_IMPERIAL, Reminder.UNITS_AUTO);
        notifOn = Reminder.readBool(Reminder.K_NOTIF_ON, true);
        notifMode = readNum(Reminder.K_NOTIF_MODE, Reminder.MODE_STD, Reminder.MODE_CUSTOM, Reminder.MODE_STD);
        notifStart = readNum(Reminder.K_NOTIF_START, 0, Reminder.TIME_LAST, -1);
        notifEnd = readNum(Reminder.K_NOTIF_END, 0, Reminder.TIME_LAST, -1);
        if (!Reminder.isValidTime(notifStart) || !Reminder.isValidTime(notifEnd)
                || notifEnd < notifStart + Reminder.TIME_STEP) {
            notifStart = Reminder.STD_START;
            notifEnd = Reminder.STD_END;
        }
        notifInterval = readNum(Reminder.K_NOTIF_INTERVAL, 30, 180, Reminder.STD_INTERVAL);
        if (!Reminder.isValidInterval(notifInterval)) {
            notifInterval = Reminder.STD_INTERVAL;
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
        if (WaterLogic.shouldRoll(histDay, t)) {
            history = WaterLogic.rollHistory(history, day, WaterLogic.percent(total, dayGoal()), t);
            histDay = t;
            Application.Storage.setValue(K_HIST_DAY, histDay);
            Application.Storage.setValue(K_HISTORY, history as Array<Application.Storage.ValueType>);
        }
        day = t;
        total = 0;
        undo = [] as Array<Number>;
        smartExtra = 0;
        // K_TOTAL before K_DAY: the background never sees today's day with yesterday's total.
        Application.Storage.setValue(K_TOTAL, total);
        saveUndo();
        Application.Storage.setValue(K_SMART_EXTRA, smartExtra);
        Application.Storage.setValue(K_DAY, day);
        return true;
    }

    function saveUndo() as Void {
        Application.Storage.setValue(K_UNDO, undo as Array<Application.Storage.ValueType>);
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
        undo = WaterLogic.pushUndo(undo, add);
        Application.Storage.setValue(K_TOTAL, total);
        saveUndo();
        Application.Storage.setValue(Reminder.K_LAST_LOG, Time.now().value());
        setTipSeen();
        var g = dayGoal();
        lastCrossed = (lastBefore < g && total >= g);
        var oldBest = best;
        evaluateGoal();
        lastAnim = WaterLogic.animFlags(lastCrossed, goalAnimDay == day, oldBest, best);
        if (lastAnim != 0) {
            goalAnimDay = day;
            Application.Storage.setValue(K_GOAL_ANIM_DAY, goalAnimDay);
        }
        return add;
    }

    // ml of the addition Undo would remove (0 = nothing to undo).
    function undoPeek() as Number {
        refreshDay();
        var n = undo.size();
        return (n > 0) ? undo[n - 1] : 0;
    }

    // Removes today's last addition. Returns the ml removed (0 = nothing).
    // The goal animation day is kept: crossing again today does not replay it.
    function undoLast() as Number {
        var ml = undoPeek();
        if (ml <= 0) {
            return 0;
        }
        undo = undo.slice(0, undo.size() - 1);
        total -= ml;
        if (total < 0) {
            total = 0;
        }
        // Stack before total: an interruption can lose an undo, never undo twice.
        saveUndo();
        Application.Storage.setValue(K_TOTAL, total);
        uncountToday();
        return ml;
    }

    // Total = 0; undoes today's streak count if there was one.
    // The goal animation day is kept: crossing again today does not replay it.
    function resetToday() as Void {
        refreshDay();
        total = 0;
        undo = [] as Array<Number>;
        Application.Storage.setValue(K_TOTAL, total);
        saveUndo();
        uncountToday();
    }

    function setGoal(ml as Number) as Void {
        refreshDay();
        goal = WaterLogic.clamp(ml, WaterLogic.GOAL_MIN, WaterLogic.GOAL_MAX);
        Application.Storage.setValue(K_GOAL, goal);
        evaluateGoal();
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

    function setSounds(on as Boolean) as Void {
        sounds = on;
        Application.Storage.setValue(K_SOUNDS, on);
    }

    // ---- Reminders ----

    function setNotifOn(on as Boolean) as Void {
        notifOn = on;
        Application.Storage.setValue(Reminder.K_NOTIF_ON, on);
        syncReminder();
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
                if (!(cur instanceof Time.Duration) || cur.value() != sec) {
                    Background.registerForTemporalEvent(new Time.Duration(sec));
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
