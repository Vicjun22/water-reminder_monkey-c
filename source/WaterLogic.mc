import Toybox.Lang;

// Pure logic: dates as day numbers, streak, goal, undo stack, units grid.
// No Storage, no UI, no clock: everything here is testable.
module WaterLogic {

    const ML_PER_KG = 35;
    const GOAL_ROUND = 50;

    // Weight is stored in tenths of kg (v3).
    const WEIGHT_MIN = 300;
    const WEIGHT_MAX = 2000;
    const WEIGHT_DEFAULT = 700;

    const GOAL_MIN = Reminder.GOAL_MIN;
    const GOAL_MAX = Reminder.GOAL_MAX;
    const GOAL_DEFAULT = Reminder.GOAL_DEFAULT;

    // Sanity ceiling for a day's total (ml). There is no cap at the goal.
    const TOTAL_MAX = Reminder.TOTAL_MAX;
    const STREAK_MAX = 99999;

    // Undo stack: last additions of today (spec 02).
    const UNDO_MAX = 5;

    // A new best streak is celebrated only from this value on (spec 07).
    const RECORD_MIN = 2;

    // Animation flags (spec 07). Order of play: goal, then record.
    const ANIM_GOAL = 1;
    const ANIM_BEST = 2;

    // Feedback cues at the start of each animation.
    const CUE_VIBE = 1;
    const CUE_TONE = 2;

    // 7-day history (spec 08): percent of the day's goal per day, -1 = no data.
    const HIST_SIZE = 7;
    const HIST_NONE = -1;
    const PCT_MAX = 999;

    // Smart goal (Etapa 4): +500 ml per hour of workout, rounded to 50, <= +1500 / day.
    const SMART_ML_PER_H = 500;
    const SMART_MAX = Reminder.SMART_MAX;

    // Day rollover check: 2 s after local midnight.
    const MIDNIGHT_SLACK_MS = 2000;

    function dayNumber(year as Number, month as Number, day as Number) as Number {
        return Reminder.dayNumber(year, month, day);
    }

    function clamp(v as Number, lo as Number, hi as Number) as Number {
        if (v < lo) { return lo; }
        if (v > hi) { return hi; }
        return v;
    }

    // Nearest value of the grid lo, lo+step, ... (clamped to [lo, hi]).
    function snap(v as Number, lo as Number, hi as Number, step as Number) as Number {
        var k = (clamp(v, lo, hi) - lo + step / 2) / step;
        return clamp(lo + k * step, lo, hi);
    }

    // 35 ml/kg (weight in tenths of kg), rounded to the nearest 50 ml, in [GOAL_MIN, GOAL_MAX].
    function goalFromWeight(dkg as Number) as Number {
        var unit = 10 * GOAL_ROUND;
        var goal = ((dkg * ML_PER_KG + unit / 2) / unit) * GOAL_ROUND;
        return clamp(goal, GOAL_MIN, GOAL_MAX);
    }

    // Tenths of kg <-> display units (rounded).
    function dkgToKg(dkg as Number) as Number {
        return (dkg + 5) / 10;
    }

    function dkgToLb(dkg as Number) as Number {
        return (dkg / 4.53592 + 0.5).toNumber();
    }

    function lbToDkg(lb as Number) as Number {
        return (lb * 4.53592 + 0.5).toNumber();
    }

    // What an addition of n ml really adds: everything, up to TOTAL_MAX.
    function addable(total as Number, n as Number) as Number {
        var r = TOTAL_MAX - total;
        if (n <= 0 || r <= 0) {
            return 0;
        }
        return n < r ? n : r;
    }

    // Undo stack with ml pushed on top (last element); keeps the last UNDO_MAX.
    function pushUndo(stack as Array<Number>, ml as Number) as Array<Number> {
        var s = stack.add(ml);
        if (s.size() > UNDO_MAX) {
            s = s.slice(s.size() - UNDO_MAX, null);
        }
        return s;
    }

    // Validated undo stack read from storage: Numbers in [1, TOTAL_MAX], at most
    // UNDO_MAX, and never more than the day's total in sum (oldest dropped first).
    function cleanUndo(v as Object?, total as Number) as Array<Number> {
        var out = [] as Array<Number>;
        if (!(v instanceof Array)) {
            return out;
        }
        for (var i = 0; i < v.size(); i++) {
            var e = v[i];
            if (e instanceof Number && e > 0 && e <= TOTAL_MAX) {
                out.add(e);
            }
        }
        if (out.size() > UNDO_MAX) {
            out = out.slice(out.size() - UNDO_MAX, null);
        }
        while (out.size() > 0 && sum(out) > total) {
            out = out.slice(1, null);
        }
        return out;
    }

    function sum(a as Array<Number>) as Number {
        var s = 0;
        for (var i = 0; i < a.size(); i++) {
            s += a[i];
        }
        return s;
    }

    // Streak value after the goal is met on `today`.
    // lastGoalDay == today: already counted; == yesterday: continues; else restarts.
    function streakAfterGoal(today as Number, streak as Number, lastGoalDay as Number) as Number {
        if (lastGoalDay == today) {
            return streak;
        }
        if (lastGoalDay == today - 1) {
            return streak + 1;
        }
        return 1;
    }

    // Streak to show today: alive if the goal was met today or yesterday.
    // lastGoalDay = today + 1 (time zone moved back) keeps the streak; further in the
    // future is an invalid date (wrong clock, corrupted value): streak broken.
    function currentStreak(today as Number, streak as Number, lastGoalDay as Number) as Number {
        if (lastGoalDay >= today - 1 && lastGoalDay <= today + 1) {
            return streak;
        }
        return 0;
    }

    // True when stored data must be reset: it belongs to an earlier day, or it is
    // more than 1 day in the future (wrong clock / corrupted value; would freeze the day).
    // One day back (time zone moved back) is NOT a new day: the total is kept.
    function isNewDay(storedDay as Number, today as Number) as Boolean {
        return today > storedDay || storedDay > today + 1;
    }

    // Real integer percentage, no ceiling (e.g. 140).
    function percent(total as Number, goal as Number) as Number {
        if (goal <= 0 || total <= 0) {
            return 0;
        }
        return (total * 100) / goal;
    }

    function isNewRecord(oldBest as Number, newBest as Number) as Boolean {
        return newBest > oldBest && newBest >= RECORD_MIN;
    }

    // Animations for one addition. Both only the first time the goal is
    // crossed on a day (Reset today / Undo + crossing again does not replay them).
    function animFlags(crossed as Boolean, animatedToday as Boolean,
            oldBest as Number, newBest as Number) as Number {
        if (!crossed || animatedToday) {
            return 0;
        }
        var f = ANIM_GOAL;
        if (isNewRecord(oldBest, newBest)) {
            f |= ANIM_BEST;
        }
        return f;
    }

    // Next animation to play from a queue of flags (goal first), 0 = none.
    function nextAnim(queue as Number) as Number {
        if ((queue & ANIM_GOAL) != 0) {
            return ANIM_GOAL;
        }
        if ((queue & ANIM_BEST) != 0) {
            return ANIM_BEST;
        }
        return 0;
    }

    // Cues played at the start of each animation.
    // Tone only where the build supports app sounds and the setting is on.
    function animCues(vibrationOn as Boolean, soundsOn as Boolean, soundCapable as Boolean) as Number {
        var c = 0;
        if (vibrationOn) {
            c |= CUE_VIBE;
        }
        if (soundCapable && soundsOn) {
            c |= CUE_TONE;
        }
        return c;
    }

    // ms from a local time of day (seconds since 0:00) to the next midnight + slack.
    function msToMidnight(secOfDay as Number) as Number {
        var s = clamp(secOfDay, 0, 86399);
        return (86400 - s) * 1000 + MIDNIGHT_SLACK_MS;
    }

    // Notification action payload check (spec 09): [ACTION_ADD / ACTION_POST, day, sec, ml]
    // for today, not processed yet (lastSec = last processed notification time, -1 = none),
    // ml = the bottle shown on the button (audit B3), in the bottle range.
    // Returns [sec to record, ml to add], or null to ignore.
    function actionId(data as Object?, today as Number, lastSec as Number) as [Number, Number]? {
        if (!(data instanceof Array) || data.size() != 4) {
            return null;
        }
        var t = data[0];
        var d = data[1];
        var s = data[2];
        var ml = data[3];
        if (!(t instanceof Number && d instanceof Number && s instanceof Number && ml instanceof Number)) {
            return null;
        }
        if ((t != Reminder.ACTION_ADD && t != Reminder.ACTION_POST)
                || d != today || s < 0 || s == lastSec
                || ml < Reminder.BOTTLE_MIN || ml > Reminder.BOTTLE_MAX) {
            return null;
        }
        return [s, ml];
    }

    // ---- 7-day history ----

    // Validated history from storage: HIST_SIZE Numbers in [-1, PCT_MAX]; bad entries -> -1.
    function cleanHistory(v as Object?) as Array<Number> {
        var out = new Array<Number>[HIST_SIZE];
        for (var i = 0; i < HIST_SIZE; i++) {
            out[i] = HIST_NONE;
        }
        if (v instanceof Array && v.size() == HIST_SIZE) {
            for (var i = 0; i < HIST_SIZE; i++) {
                var e = v[i];
                if (e instanceof Number && e >= HIST_NONE && e <= PCT_MAX) {
                    out[i] = e;
                }
            }
        }
        return out;
    }

    // Day rollover: hist holds the HIST_SIZE days before oldDay (last = oldDay - 1).
    // Returns the days before `today`: oldDay's percent, then 0 for each day the app
    // was not opened. oldDay unknown (< 0) or in the future: nothing is known (-1).
    function rollHistory(hist as Array<Number>, oldDay as Number, oldPct as Number,
            today as Number) as Array<Number> {
        var out = hist.slice(0, null);
        if (oldDay < 0 || oldDay >= today) {
            return (oldDay < 0 || oldDay > today + 1) ? cleanHistory(null) : out;
        }
        var gap = today - oldDay;
        if (gap > HIST_SIZE + 1) {
            gap = HIST_SIZE + 1;    // older entries would fall out anyway
        }
        out.add(clamp(oldPct, 0, PCT_MAX));
        for (var i = 1; i < gap; i++) {
            out.add(0);
        }
        return out.slice(out.size() - HIST_SIZE, null);
    }

    // History roll needed: not rolled to `today` yet (unknown or invalid future: yes).
    function shouldRoll(histDay as Number, today as Number) as Boolean {
        return histDay < today || histDay > today + 1;
    }

    // ---- Smart goal ----

    // ml for one workout: 500 ml/h, proportional, rounded to the nearest 50.
    // Duration limited to 24 h first: no overflow, no absurd value (audit B2).
    function smartMl(durSec as Number) as Number {
        if (durSec <= 0) {
            return 0;
        }
        var d = clamp(durSec, 0, 86400);
        var unit = 3600 * GOAL_ROUND;
        return ((d * SMART_ML_PER_H + unit / 2) / unit) * GOAL_ROUND;
    }

    // Counts the activities of today (start >= dayStart) that started after lastStart
    // and not in the future, each once. acts: [startSec, durSec].
    // Returns [new extra (<= SMART_MAX), new lastStart].
    function smartPlan(acts as Array<[Number, Number]>, dayStart as Number, nowSec as Number,
            lastStart as Number, extra as Number) as [Number, Number] {
        var e = extra;
        var last = lastStart;
        for (var i = 0; i < acts.size(); i++) {
            var a = acts[i];
            if (a[0] >= dayStart && a[0] <= nowSec && a[0] > lastStart) {
                e += smartMl(a[1]);
                if (a[0] > last) {
                    last = a[0];
                }
            }
        }
        return [clamp(e, 0, SMART_MAX), last];
    }

    // ---- START short press (main screen), independent of the event order ----
    // One press cycle sees two signals: onSelect (SEL) and a short release (REL).
    // The action fires when the second one arrives, or on a timeout after REL alone
    // (onSelect lost). Exactly once per cycle: DONE absorbs everything after it.
    const PRESS_SEL = 1;
    const PRESS_REL = 2;
    const PRESS_TIMEOUT = 4;    // event only
    const PRESS_DONE = 8;
    const PRESS_OPEN = 16;      // result flag: open Add water now

    function pressStep(state as Number, ev as Number) as Number {
        if ((state & PRESS_DONE) != 0) {
            return state;
        }
        if (ev == PRESS_TIMEOUT) {
            return ((state & PRESS_REL) != 0) ? (PRESS_DONE | PRESS_OPEN) : state;
        }
        var s = state | ev;
        if ((s & PRESS_SEL) != 0 && (s & PRESS_REL) != 0) {
            return PRESS_DONE | PRESS_OPEN;
        }
        return s;
    }
}
