import Toybox.Activity;
import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.Notifications;
import Toybox.System;
import Toybox.Time;
import Toybox.UserProfile;

// Background service (spec 09).
// A) Reminder: one recurring temporal event (Duration = interval); each run decides
//    with Reminder.shouldRemind and shows a notification.
// B) Post-workout question: activity completed event; asks for workouts >= 10 min,
//    ignoring the reminder window and the goal.
// C) Evening summary (0.6.0): once a day near the end of the window, if the goal is open.
// All have the buttons "+<bottle> <unit>" and "+<small cup> <unit>" (1.1.0). Reads only
// the keys it needs and writes only K_LAST_REMIND and K_NIGHT_DAY. Nothing when "Do not
// disturb" or asleep, or with reminders paused today; reminder and evening summary
// also not on an inactive day (step 1b) nor off the wrist with "On wrist only" (1.3.0).
(:background)
class ReminderService extends System.ServiceDelegate {

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        // An exception here must never take the service down.
        try {
            var now = Time.now();
            var today = Reminder.dayOf(now);
            // Read once, shared by the decision and the complication (audit P2-1).
            var stored = Reminder.readNum(Reminder.K_DAY, 0, Reminder.DAY_MAX, -1);
            var total = Reminder.todayTotal(today);
            var goal = Reminder.goalToday(today);
            try {
                remind(now, today, total, goal);
            } catch (e) {
            }
            // The background never changes the total: the watch face complication only
            // needs it when the day turned without the app (0 % of the new day).
            if (stored != today && stored != today + 1) {
                Publish.update(total, goal);
            }
        } catch (e) {
        }
        // End the process now instead of waiting for the system timeout (battery).
        Background.exit(null);
    }

    function onActivityCompleted(activity as { :sport as Activity.Sport, :subSport as Activity.SubSport }) as Void {
        try {
            if (Toybox has :Notifications) {
                var now = Time.now();
                var sec = now.value();
                var today = Reminder.dayOf(now);
                // 1) reminders off or paused today: nothing (active days do not apply to
                // the question, beta decision 1.1.0). Cheap reads first; the profile
                // (sleep time) is read only after them (audit P3-2).
                if (Reminder.postOn(today) && !quiet() && Reminder.shouldAskPost(true, Workouts.lastDuration(sec))) {
                    var imp = Reminder.imperial();
                    var unit = Reminder.volUnit(imp);
                    notify(Rez.Strings.PostWorkoutTitle, progress(Reminder.todayTotal(today),
                        Reminder.goalToday(today), imp, unit), Reminder.ACTION_POST, today, sec, imp, unit);
                }
            }
        } catch (e) {
        }
        Background.exit(null);
    }

    private function remind(now as Time.Moment, today as Number, total as Number, goal as Number) as Void {
        if (!(Toybox has :Notifications) || !Reminder.readBool(Reminder.K_NOTIF_ON, true)) {
            return;     // 1) reminders off
        }
        if (!Reminder.dayOn(today)) {
            return;     // 1b) inactive day or paused today: nothing, nothing written
        }
        // Cheap checks first (most runs stop here): window, then goal.
        var ct = System.getClockTime();
        var nowMin = ct.hour * 60 + ct.min;
        var sch = Reminder.schedule();
        if (nowMin < sch[0] || nowMin > sch[1] || total >= goal) {
            return;
        }
        // Full decision (same pure function as the tests). "Do not disturb" / sleep and
        // the workout are checked only if something would be shown (audit P2-3); so is
        // "On wrist only" (1.3.0, step 3; the post-workout question ignores it).
        var sec = now.value();
        var r = Reminder.shouldRemind(nowMin, sch[0], sch[1], total, goal, sec,
                Reminder.readNum(Reminder.K_LAST_LOG, 0, Reminder.DAY_MAX, -1),
                Reminder.readNum(Reminder.K_LAST_REMIND, 0, Reminder.DAY_MAX, -1),
                sch[2], false, Reminder.readBool(Reminder.K_PACE, true),
                Reminder.readNum(Reminder.K_NIGHT_DAY, 0, Reminder.DAY_MAX, -1) == today);
        if (r == Reminder.DECIDE_NONE || quiet()) {
            return;     // 3) nothing written, the next run tries again
        }
        var info = Wrist.info();    // one read for the workout and the wrist (audit P3-3)
        if (inActivity(info) || (Reminder.readBool(Reminder.K_WRIST, false) && Wrist.off(info))) {
            return;     // 4) / 3) off the wrist: nothing written
        }
        var imp = Reminder.imperial();
        var unit = Reminder.volUnit(imp);     // loaded once per notification (audit P3-6)
        if (r == Reminder.DECIDE_NIGHT) {
            // Marked before showing: never two summaries on one day (one per run anyway).
            Application.Storage.setValue(Reminder.K_NIGHT_DAY, today);
            Application.Storage.setValue(Reminder.K_LAST_REMIND, sec);
            night(today, sec, goal - total, imp, unit);
            return;
        }
        Application.Storage.setValue(Reminder.K_LAST_REMIND, sec);
        notify(Rez.Strings.ReminderTitle, progress(total, goal, imp, unit), Reminder.ACTION_ADD, today, sec, imp, unit);
    }

    // Evening summary (spec 09 C): record variant if meeting the goal today beats the
    // best streak, otherwise "<left> to reach your goal".
    private function night(today as Number, sec as Number, left as Number, imp as Boolean, unit as String) as Void {
        var leftText = Reminder.volLeft(left, imp).toString() + " " + unit;
        var rec = Reminder.nightRecord(today,
            Reminder.readNum(Reminder.K_STREAK, 0, Reminder.STREAK_MAX, 0),
            Reminder.readNum(Reminder.K_LAST_GOAL_DAY, -1, Reminder.DAY_MAX, -1),
            Reminder.readNum(Reminder.K_BEST, 0, Reminder.STREAK_MAX, 0));
        if (rec > 0) {
            notify(Rez.Strings.NightRecordTitle,
                Lang.format(Application.loadResource(Rez.Strings.NightRecordBody) as String, [leftText, rec]),
                Reminder.ACTION_NIGHT, today, sec, imp, unit);
        } else {
            notify(Rez.Strings.NightTitle,
                Lang.format(Application.loadResource(Rez.Strings.NightBody) as String, [leftText]),
                Reminder.ACTION_NIGHT, today, sec, imp, unit);
        }
    }

    // "1250 / 2500 ml"
    private function progress(total as Number, goal as Number, imp as Boolean, unit as String) as String {
        return Lang.format(Application.loadResource(Rez.Strings.ReminderBody) as String,
            [Reminder.volNum(total, imp), Reminder.volNum(goal, imp), unit]);
    }

    // Notification with the buttons "+<bottle>" and "+<small cup>" (spec 09, 1.1.0).
    // Action payload: type + day + time of this notification, so the app adds it
    // at most once and never on another day (idempotent: both buttons share the id,
    // tapping both adds only the first).
    private function notify(title as ResourceId, body as String, type as Number, today as Number,
            sec as Number, imp as Boolean, unit as String) as Void {
        // The ml go in the payload: the button adds exactly what it shows (audit B3).
        var ml = Reminder.bottle();
        var acts = [button(type, today, sec, ml, imp, unit)] as Array<Notifications.Action>;
        var cup = Reminder.smallCup(Reminder.quick(imp), ml, imp);
        if (cup > 0) {
            acts.add(button(type, today, sec, cup, imp, unit));
        }
        Notifications.showNotification(title, "", {
            :body => body,
            :data => 0,
            :dismissPrevious => true,   // one notification of the app at a time
            :actions => acts
        });
    }

    private function button(type as Number, today as Number, sec as Number, ml as Number,
            imp as Boolean, unit as String) as Notifications.Action {
        return { :label => "+" + Reminder.volNum(ml, imp).toString() + " " + unit,
            :data => [type, today, sec, ml] };
    }

    // "Do not disturb" on, or the user's sleep time (0.6.0). getProfile() is read ONLY
    // for sleepTime / wakeTime (CLAUDE.md): never another field, never stored or shown.
    private function quiet() as Boolean {
        var ds = System.getDeviceSettings();
        if ((ds has :doNotDisturb) && ds.doNotDisturb == true) {   // null-safe (audit M4)
            return true;
        }
        if (!(Toybox has :UserProfile) || !(UserProfile has :getProfile)) {
            return false;
        }
        var p = UserProfile.getProfile();
        if (p == null || !(p has :sleepTime) || !(p has :wakeTime)) {
            return false;
        }
        var sl = p.sleepTime;
        var wk = p.wakeTime;
        if (sl == null || wk == null) {
            return false;
        }
        var ct = System.getClockTime();
        return Reminder.inSleep(ct.hour * 3600 + ct.min * 60 + ct.sec, sl.value() % 86400, wk.value() % 86400);
    }

    // Workout running or paused on the watch. Any doubt -> false (do not block).
    private function inActivity(info as Activity.Info?) as Boolean {
        if (info == null || !(info has :timerState)) {
            return false;
        }
        var st = (info as Activity.Info).timerState;
        return st == Activity.TIMER_STATE_ON || st == Activity.TIMER_STATE_PAUSED;
    }
}
