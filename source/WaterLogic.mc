import Toybox.Lang;

// Pure logic: dates as day numbers, streak, goal, today's log, units grid.
// No Storage, no UI, no clock: everything here is testable.
module WaterLogic {

    const ML_PER_KG = 35;
    const GOAL_ROUND = 50;

    // Weight is stored in tenths of kg (v3).
    const WEIGHT_MIN = 300;
    const WEIGHT_MAX = 2000;
    const WEIGHT_DEFAULT = 700;
    const DKG_PER_LB = 4.53592;     // tenths of kg per pound

    const GOAL_MIN = Reminder.GOAL_MIN;
    const GOAL_MAX = Reminder.GOAL_MAX;
    const GOAL_DEFAULT = Reminder.GOAL_DEFAULT;

    // Sanity ceiling for a day's total (ml). There is no cap at the goal.
    const TOTAL_MAX = Reminder.TOTAL_MAX;
    const STREAK_MAX = Reminder.STREAK_MAX;

    // Today's log (spec 12): entries kept, unknown minute, encoding base.
    const LOG_MAX = 30;
    const LOG_UNKNOWN = 1440;       // minute of a log entry with unknown time
    const LOG_SHIFT = 65536;

    // A new best streak is celebrated only from this value on (spec 07).
    const RECORD_MIN = Reminder.RECORD_MIN;

    // Animation flags (spec 07). Order of play: goal, streak milestone (replaces the
    // record) or record, volume milestone.
    const ANIM_GOAL = 1;
    const ANIM_BEST = 2;
    const ANIM_MEDAL_SEQ = 4;
    const ANIM_MEDAL_VOL = 8;

    // Milestones (spec 08 page 4): bit i = MEDAL_DAYS[i] days of streak; MEDAL_VOL = 100 L.
    // MEDAL_SEQ_BITS = (1 << MEDAL_DAYS.size()) - 1, MEDAL_VOL = 1 << MEDAL_DAYS.size(),
    // MEDAL_ALL = both: change them together with MEDAL_DAYS.
    const MEDAL_DAYS = [7, 30, 100, 365] as Array<Number>;
    const MEDAL_SEQ_BITS = 15;
    const MEDAL_VOL = 16;
    const MEDAL_VOL_ML = 100000;
    const MEDAL_ALL = 31;

    // Lifetime total (ml) ceiling: far beyond any real use, below 2^31.
    const LIFE_MAX = 2000000000;

    // Feedback cues at the start of each animation.
    const CUE_VIBE = 1;
    const CUE_TONE = 2;

    // Sounds (1.2.0, spec 14). Events: index into Store.tones and offset of the storage key.
    const EV_GOAL = 0;
    const EV_BEST = 1;
    const EV_MEDAL = 2;
    // Stable sound ids (stored; never renumber). 1-3: Classic is always the system tone;
    // Alert / Bird are ToneProfile imitations on Caps.CUSTOM_TONES builds (system
    // TONE_ALERT_HI / TONE_CANARY elsewhere); 10-13: custom melodies, only with CUSTOM_TONES.
    const TONE_NONE = 0;
    const TONE_CLASSIC = 1;     // Attention.TONE_SUCCESS (the sound before 1.2.0)
    const TONE_ALERT = 2;       // ToneProfile on CUSTOM_TONES, else Attention.TONE_ALERT_HI
    const TONE_BIRD = 3;        // ToneProfile on CUSTOM_TONES, else Attention.TONE_CANARY
    const TONE_FANFARE = 10;
    const TONE_DROP = 11;
    const TONE_VICTORY = 12;
    const TONE_BELL = 13;

    // 30-day history (0.6.0, spec 08): percent of the day's goal per day and, in a
    // parallel array, ml per day; -1 = no data. Index HIST_SIZE - 1 = yesterday.
    const HIST_SIZE = 30;
    const HIST_OLD_SIZE = 7;        // v4 history, migrated by padding the older days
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
        return (dkg / DKG_PER_LB + 0.5).toNumber();
    }

    function lbToDkg(lb as Number) as Number {
        return (lb * DKG_PER_LB + 0.5).toNumber();
    }

    // What an addition of n ml really adds: everything, up to TOTAL_MAX.
    function addable(total as Number, n as Number) as Number {
        var r = TOTAL_MAX - total;
        if (n <= 0 || r <= 0) {
            return 0;
        }
        return n < r ? n : r;
    }

    // ---- Today's log (1.1.0, spec 12) ----
    // Entry = minute of the day x 65536 + ml (minute LOG_UNKNOWN = time unknown, migrated
    // from the 0.x undo stack). Oldest first, newest last; at most LOG_MAX.

    function logEntry(minute as Number, ml as Number) as Number {
        return clamp(minute, 0, LOG_UNKNOWN) * LOG_SHIFT + clamp(ml, 1, LOG_SHIFT - 1);
    }

    function logMl(e as Number) as Number {
        return e % LOG_SHIFT;
    }

    function logMin(e as Number) as Number {
        return e / LOG_SHIFT;
    }

    // Log with e appended; the oldest beyond LOG_MAX leaves the list (it becomes part
    // of "Earlier": the total does not change).
    function pushLog(log as Array<Number>, e as Number) as Array<Number> {
        var s = log.add(e);
        if (s.size() > LOG_MAX) {
            s = s.slice(s.size() - LOG_MAX, null);
        }
        return s;
    }

    // Validated log from storage: valid entries only, at most LOG_MAX (newest kept) and
    // never more than the day's total in sum (oldest dropped first).
    function cleanLog(v as Object?, total as Number) as Array<Number> {
        var out = [] as Array<Number>;
        if (!(v instanceof Array)) {
            return out;
        }
        for (var i = 0; i < v.size(); i++) {
            var e = v[i];
            if (e instanceof Number && e > 0 && logMin(e) <= LOG_UNKNOWN && logMl(e) > 0) {
                out.add(e);
            }
        }
        if (out.size() > LOG_MAX) {
            out = out.slice(out.size() - LOG_MAX, null);
        }
        while (out.size() > 0 && logSum(out) > total) {
            out = out.slice(1, null);
        }
        return out;
    }

    // 0.x undo stack (ml, oldest first) -> log entries with unknown time.
    function logFromUndo(v as Object?, total as Number) as Array<Number> {
        var out = [] as Array<Number>;
        if (v instanceof Array) {
            for (var i = 0; i < v.size(); i++) {
                var e = v[i];
                if (e instanceof Number && e > 0 && e < LOG_SHIFT) {
                    out.add(logEntry(LOG_UNKNOWN, e));
                }
            }
        }
        return cleanLog(out, total);
    }

    // Index of the newest occurrence of e, -1 = not there.
    function logFind(log as Array<Number>, e as Number) as Number {
        for (var i = log.size() - 1; i >= 0; i--) {
            if (log[i] == e) {
                return i;
            }
        }
        return -1;
    }

    function logSum(log as Array<Number>) as Number {
        var s = 0;
        for (var i = 0; i < log.size(); i++) {
            s += logMl(log[i]);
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
        return Reminder.isNewRecord(oldBest, newBest);
    }

    // Animations for one addition. Both only the first time the goal is
    // crossed on a day (Reset today / Undo + crossing again does not replay them).
    // newMedals: milestone bits lit by this addition. A streak milestone is always a
    // record too: it replaces the record animation (spec 07 C).
    function animFlags(crossed as Boolean, animatedToday as Boolean,
            oldBest as Number, newBest as Number, newMedals as Number) as Number {
        var f = 0;
        if (crossed && !animatedToday) {
            f = ANIM_GOAL;
            if (isNewRecord(oldBest, newBest)) {
                f |= ANIM_BEST;
            }
        }
        if ((newMedals & MEDAL_SEQ_BITS) != 0) {
            f = (f | ANIM_MEDAL_SEQ) & ~ANIM_BEST;
        }
        if ((newMedals & MEDAL_VOL) != 0) {
            f |= ANIM_MEDAL_VOL;
        }
        return f;
    }

    // Next animation to play from a queue of flags, 0 = none.
    function nextAnim(queue as Number) as Number {
        var order = [ANIM_GOAL, ANIM_MEDAL_SEQ, ANIM_BEST, ANIM_MEDAL_VOL];
        for (var i = 0; i < order.size(); i++) {
            if ((queue & order[i]) != 0) {
                return order[i];
            }
        }
        return 0;
    }

    // Milestones reached by a best streak and a volume (ml) as bits.
    function medalBits(best as Number, volMl as Number) as Number {
        var b = 0;
        for (var i = 0; i < MEDAL_DAYS.size(); i++) {
            if (best >= MEDAL_DAYS[i]) {
                b |= (1 << i);
            }
        }
        if (volMl >= MEDAL_VOL_ML) {
            b |= MEDAL_VOL;
        }
        return b;
    }

    // Largest streak milestone in bits (days), 0 = none.
    function medalDays(bits as Number) as Number {
        var d = 0;
        for (var i = 0; i < MEDAL_DAYS.size(); i++) {
            if ((bits & (1 << i)) != 0) {
                d = MEDAL_DAYS[i];
            }
        }
        return d;
    }

    // "Close to the record" (spec 08 page 1): days with the goal still needed to beat
    // the best streak (1-3), 0 = do not show. cur counts today only if the goal is met.
    function nearRecord(best as Number, cur as Number, metToday as Boolean) as Number {
        var n = best - cur + 1;
        if (best < RECORD_MIN || cur < 1 || n < 1 || n > 3 || (metToday && cur == best)) {
            return 0;
        }
        return n;
    }

    // Cues played at the start of each animation. Tone only where the build supports
    // app sounds, the event's sound is not "No sound" and the watch is not silenced
    // (tones off or Do not disturb).
    function animCues(vibrationOn as Boolean, tone as Number, soundCapable as Boolean,
            silenced as Boolean) as Number {
        var c = 0;
        if (vibrationOn) {
            c |= CUE_VIBE;
        }
        if (soundCapable && tone != TONE_NONE && !silenced) {
            c |= CUE_TONE;
        }
        return c;
    }

    // Sound event of an animation: goal, record, or medal (streak or volume milestone).
    function soundEvent(anim as Number) as Number {
        return (anim == ANIM_GOAL) ? EV_GOAL : ((anim == ANIM_BEST) ? EV_BEST : EV_MEDAL);
    }

    // Sound ids offered in the choice menu, in display order (spec 14).
    function toneList(custom as Boolean) as Array<Number> {
        return custom
            ? [TONE_NONE, TONE_CLASSIC, TONE_ALERT, TONE_BIRD, TONE_FANFARE, TONE_DROP, TONE_VICTORY, TONE_BELL]
            : [TONE_NONE, TONE_CLASSIC, TONE_ALERT, TONE_BIRD];
    }

    // Build default of an event: No sound where sounds start off (defOn = Caps.SOUND_DEFAULT_ON),
    // else Fanfare / Victory / Bell with custom melodies, Classic otherwise.
    function toneDefault(event as Number, custom as Boolean, defOn as Boolean) as Number {
        if (!defOn) {
            return TONE_NONE;
        }
        if (!custom) {
            return TONE_CLASSIC;
        }
        return (event == EV_GOAL) ? TONE_FANFARE : ((event == EV_BEST) ? TONE_VICTORY : TONE_BELL);
    }

    // Effective sound of an event from a stored value: invalid, or a custom melody on a
    // build without them -> the build default; absent -> the build default, or "No sound"
    // while the old "App sounds" off is still stored (v6 -> v7 migration cut short).
    function toneResolve(raw as Object?, event as Number, custom as Boolean, defOn as Boolean,
            legacyOff as Boolean) as Number {
        if (raw instanceof Number && toneList(custom).indexOf(raw) >= 0) {
            return raw;
        }
        return (raw == null && legacyOff) ? TONE_NONE : toneDefault(event, custom, defOn);
    }

    // ms from a local time of day (seconds since 0:00) to the next midnight + slack.
    function msToMidnight(secOfDay as Number) as Number {
        var s = clamp(secOfDay, 0, 86399);
        return (86400 - s) * 1000 + MIDNIGHT_SLACK_MS;
    }

    // Notification action payload check (spec 09): [ACTION_ADD / POST / NIGHT, day, sec, ml]
    // for today, newer than the last one processed (lastSec = its time, -1 = none; an older
    // notification of the same day is refused too, audit M3),
    // ml = the amount shown on the button (bottle or small cup, audit B3), in [50, 1500].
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
        if ((t != Reminder.ACTION_ADD && t != Reminder.ACTION_POST && t != Reminder.ACTION_NIGHT)
                || d != today || s < 0 || s <= lastSec
                || ml < Reminder.QUICK_MIN || ml > Reminder.QUICK_MAX) {
            return null;
        }
        return [s, ml];
    }

    // ---- 30-day history ----

    // Validated history from storage: HIST_SIZE Numbers in [-1, maxV]; bad entries -> -1.
    // A v4 history (7 days) keeps its days as the most recent ones.
    function cleanHistory(v as Object?, maxV as Number) as Array<Number> {
        var out = new Array<Number>[HIST_SIZE];
        for (var i = 0; i < HIST_SIZE; i++) {
            out[i] = HIST_NONE;
        }
        if (v instanceof Array && (v.size() == HIST_SIZE || v.size() == HIST_OLD_SIZE)) {
            var off = HIST_SIZE - v.size();
            for (var i = 0; i < v.size(); i++) {
                var e = v[i];
                if (e instanceof Number && e >= HIST_NONE && e <= maxV) {
                    out[off + i] = e;
                }
            }
        }
        return out;
    }

    // Day rollover: hist holds the HIST_SIZE days before oldDay (last = oldDay - 1).
    // Returns the days before `today`: oldDay's value, then 0 for each day the app
    // was not opened. oldDay unknown (< 0) or in the future: nothing is known (-1).
    function rollHistory(hist as Array<Number>, oldDay as Number, oldVal as Number,
            today as Number, maxV as Number) as Array<Number> {
        var out = hist.slice(0, null);
        if (oldDay < 0 || oldDay >= today) {
            return (oldDay < 0 || oldDay > today + 1) ? cleanHistory(null, maxV) : out;
        }
        var gap = today - oldDay;
        if (gap > HIST_SIZE + 1) {
            gap = HIST_SIZE + 1;    // older entries would fall out anyway
        }
        out.add(clamp(oldVal, 0, maxV));
        for (var i = 1; i < gap; i++) {
            out.add(0);
        }
        return out.slice(out.size() - HIST_SIZE, null);
    }

    // History roll needed: not rolled to `today` yet (unknown or invalid future: yes).
    function shouldRoll(histDay as Number, today as Number) as Boolean {
        return histDay < today || histDay > today + 1;
    }

    // Average ml of the 7 complete days before today with a known ml, -1 = none.
    function avg7(ml as Array<Number>) as Number {
        var s = 0;
        var n = 0;
        for (var i = ml.size() - 7; i < ml.size(); i++) {
            if (i >= 0 && ml[i] >= 0) {
                s += ml[i];
                n++;
            }
        }
        return (n > 0) ? (s + n / 2) / n : -1;
    }

    // Last 30 days (29 in the history + today): [days with goal met, days with data].
    // Today counts only once met (an open day is not a failure yet).
    function goalDays(pct as Array<Number>, todayPct as Number) as [Number, Number] {
        var met = 0;
        var known = 0;
        for (var i = pct.size() - (HIST_SIZE - 1); i < pct.size(); i++) {
            if (i >= 0 && pct[i] >= 0) {
                known++;
                if (pct[i] >= 100) {
                    met++;
                }
            }
        }
        if (todayPct >= 100) {
            met++;
            known++;
        }
        return [met, known];
    }

    // Local calendar date [year, month, day] of a day number (inverse of dayNumber).
    function dateOf(z0 as Number) as [Number, Number, Number] {
        var z = z0 + 719468;
        var era = (z >= 0 ? z : z - 146096) / 146097;
        var doe = z - era * 146097;
        var yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
        var y = yoe + era * 400;
        var doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
        var mp = (5 * doy + 2) / 153;
        var d = doy - (153 * mp + 2) / 5 + 1;
        var m = (mp < 10) ? mp + 3 : mp - 9;
        return [(m <= 2) ? y + 1 : y, m, d];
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
