import Toybox.Application;
import Toybox.Lang;
import Toybox.Notifications;
import Toybox.System;
import Toybox.WatchUi;

// Annotated (:background :glance) because the background service and the glance
// start through it. onStart/onStop also run there: nothing foreground-only in them.
(:background :glance)
class WaterReminderApp extends Application.AppBase {

    // Action payload from the notification that launched the app (spec 09), or null.
    private var _launch as Object? = null;
    private var _view as WatchUi.View? = null;

    function initialize() {
        AppBase.initialize();
    }

    // Only keeps the payload; it is applied after the data is loaded (getInitialView).
    function onStart(state as Dictionary?) as Void {
        if (state != null) {
            _launch = state[:launchedFromNotification] as Object?;
        }
    }

    // Leaving the app also retires the hold-START tip (spec 01). Foreground only.
    (:typecheck([disableBackgroundCheck, disableGlanceCheck]))
    function onStop(state as Dictionary?) as Void {
        if (_view != null) {
            Store.setTipSeen();
        }
    }

    (:typecheck(disableGlanceCheck))
    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new ReminderService()];
    }

    (:typecheck(disableBackgroundCheck))
    function getGlanceView() as [WatchUi.GlanceView] or [WatchUi.GlanceView, WatchUi.GlanceViewDelegate] or Null {
        return [new WaterGlanceView()];
    }

    // Foreground only.
    (:typecheck([disableBackgroundCheck, disableGlanceCheck]))
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        Store.load();
        try {
            Store.applySmart(); // smart goal: workouts done since the last open (Etapa 4)
        } catch (e) {
        }
        Units.init();
        Store.syncReminder();
        // Launched by the "+<bottle>" button: add before the first draw (idempotent).
        try {
            Feedback.addFromAction(_launch);
        } catch (e) {
            // Storage failure must never keep the app from opening (audit B1).
        }
        _launch = null;
        var view = new MainView();
        _view = view;
        // Actions chosen while the app is already running (or queued at launch).
        if (Toybox has :Notifications && Notifications has :registerForNotificationMessages) {
            Notifications.registerForNotificationMessages(method(:onNotification));
        }
        return [view, new MainDelegate(view)];
    }

    (:typecheck([disableBackgroundCheck, disableGlanceCheck]))
    function onNotification(msg as Notifications.NotificationMessage) as Void {
        try {
            if (msg.type == Notifications.NOTIFICATION_MESSAGE_TYPE_SELECTED
                    && Feedback.addFromAction(msg.action)) {
                var v = _view;
                if (v instanceof MainView) {
                    v.consumePending(); // no-op if a menu is on top: its onShow shows it
                }
            }
        } catch (e) {
            // Storage failure must not take the open app down (audit I4).
        }
    }
}
