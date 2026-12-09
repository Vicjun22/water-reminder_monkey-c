import Toybox.Activity;
import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.Notifications;
import Toybox.System;
import Toybox.Time;

// Background service (spec 09).
// A) Reminder: one recurring temporal event (Duration = interval); each run decides
//    with Reminder.shouldRemind and shows a notification.
// B) Post-workout question: activity completed event; asks for workouts >= 10 min,
//    ignoring the reminder window and the goal.
// Both have one action button, "+<bottle> <unit>". Reads only the keys it needs and
// writes only K_LAST_REMIND.
(:background)
class ReminderService extends System.ServiceDelegate {

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        // An exception here must never take the service down.
        try {
            remind();
        } catch (e) {
        }
        // End the process now instead of waiting for the system timeout (battery).
        Background.exit(null);
    }

    function onActivityCompleted(activity as { :sport as Activity.Sport, :subSport as Activity.SubSport }) as Void {
        try {
            if (Toybox has :Notifications) {
                var sec = Time.now().value();
                if (Reminder.shouldAskPost(Reminder.readBool(Reminder.K_NOTIF_ON, true),
                        Workouts.lastDuration(sec))) {
                    var today = Reminder.dayOf(Time.now());
                    notify(Rez.Strings.PostWorkoutTitle, Reminder.ACTION_POST, today, sec,
                        Reminder.todayTotal(today), Reminder.goalToday(today));
                }
            }
        } catch (e) {
        }
        Background.exit(null);
    }

    private function remind() as Void {
        if (!(Toybox has :Notifications) || !Reminder.readBool(Reminder.K_NOTIF_ON, true)) {
            return;
        }
        // Cheap checks first (most runs stop here): window, then goal.
        var ct = System.getClockTime();
        var nowMin = ct.hour * 60 + ct.min;
        var sch = Reminder.schedule();
        if (nowMin < sch[0] || nowMin > sch[1]) {
            return;
        }
        var now = Time.now();
        var today = Reminder.dayOf(now);
        var goal = Reminder.goalToday(today);
        var total = Reminder.todayTotal(today);
        if (total >= goal) {
            return;
        }
        // Full decision (same pure function as the tests).
        var sec = now.value();
        if (!Reminder.shouldRemind(nowMin, sch[0], sch[1], total, goal, sec,
                Reminder.readNum(Reminder.K_LAST_LOG, 0, Reminder.DAY_MAX, -1),
                Reminder.readNum(Reminder.K_LAST_REMIND, 0, Reminder.DAY_MAX, -1),
                sch[2] * 60, inActivity())) {
            return;
        }
        Application.Storage.setValue(Reminder.K_LAST_REMIND, sec);
        notify(Rez.Strings.ReminderTitle, Reminder.ACTION_ADD, today, sec, total, goal);
    }

    // Notification with the progress in the body and one "+<bottle>" button.
    // Action payload: type + day + time of this notification, so the app adds it
    // at most once and never on another day (idempotent).
    private function notify(title as ResourceId, type as Number, today as Number, sec as Number,
            total as Number, goal as Number) as Void {
        var imp = Reminder.imperial();
        var unit = Reminder.volUnit(imp);
        var body = Lang.format(Application.loadResource(Rez.Strings.ReminderBody) as String,
            [Reminder.volNum(total, imp), Reminder.volNum(goal, imp), unit]);
        // The ml go in the payload: the button adds exactly what it shows (audit B3).
        var ml = Reminder.bottle();
        var label = "+" + Reminder.volNum(ml, imp).toString() + " " + unit;
        Notifications.showNotification(title, "", {
            :body => body,
            :data => 0,
            :dismissPrevious => true,   // one notification of the app at a time
            :actions => [
                { :label => label, :data => [type, today, sec, ml] }
            ] as Array<Notifications.Action>
        });
    }

    // Workout running or paused on the watch. Any doubt -> false (do not block).
    private function inActivity() as Boolean {
        if (!(Toybox has :Activity) || !(Activity has :getActivityInfo)) {
            return false;
        }
        var info = Activity.getActivityInfo();
        if (info == null || !(info has :timerState)) {
            return false;
        }
        var st = info.timerState;
        return st == Activity.TIMER_STATE_ON || st == Activity.TIMER_STATE_PAUSED;
    }
}
