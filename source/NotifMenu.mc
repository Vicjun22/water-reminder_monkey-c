import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

enum NotifId {
    NOTIF_ON,
    NOTIF_PACE,
    NOTIF_MODE,
    NOTIF_START,
    NOTIF_END,
    NOTIF_INTERVAL
}

// Text for times and intervals (spec 09). Built by concatenation, no format strings.
module NotifFmt {

    const INTERVALS = [30, 45, 60, 90, 120, 180];

    // Strings loaded once, on first use: [AM, PM, min, h].
    var _s as Array<String>? = null;

    function str(i as Number) as String {
        var s = _s;
        if (s == null) {
            s = [
                WatchUi.loadResource(Rez.Strings.TimeAm) as String,
                WatchUi.loadResource(Rez.Strings.TimePm) as String,
                WatchUi.loadResource(Rez.Strings.UnitMin) as String,
                WatchUi.loadResource(Rez.Strings.UnitHour) as String
            ];
            _s = s;
        }
        return s[i];
    }

    // "8:00" / "22:30" (24 h) or "10:30 PM" (12 h). compact: "8AM", "8:30AM".
    function time(m as Number, compact as Boolean) as String {
        var hr = m / 60;
        var mn = m % 60;
        var is24 = System.getDeviceSettings().is24Hour;
        var suffix = is24 ? "" : str(hr < 12 ? 0 : 1);
        if (is24 || !compact) {
            return GlanceFmt.clock(m, is24, suffix);
        }
        hr = hr % 12;
        if (hr == 0) {
            hr = 12;
        }
        return hr.toString() + (mn == 0 ? "" : ":" + mn.format("%02d")) + suffix;
    }

    // "30 min", "1 h", "1 h 30".
    function interval(m as Number) as String {
        if (m < 60) {
            return m.toString() + " " + str(2);
        }
        var hText = (m / 60).toString() + " " + str(3);
        return (m % 60 == 0) ? hText : hText + " " + (m % 60).toString();
    }

    // "8:00-22:00, 1 h"
    function range(s as Number, e as Number, i as Number) as String {
        return time(s, true) + "-" + time(e, true) + ", " + interval(i);
    }

    function modeName(mode as Number) as String {
        return WatchUi.loadResource(mode == Reminder.MODE_CUSTOM ? Rez.Strings.NotifModeCustom : Rez.Strings.NotifModeStd) as String;
    }
}

// Reminders menu: Enabled, Pace mode, Schedule (mode), Start, End, Interval. Start / End /
// Interval are always visible with the schedule in effect; editing one of them
// switches the mode to Custom (beta review).
class NotifMenu extends WatchUi.Menu2 {

    static function open() as Void {
        WatchUi.pushView(new NotifMenu(), new NotifDelegate(), WatchUi.SLIDE_LEFT);
    }

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.NotifTitle });
        addItem(new WatchUi.ToggleMenuItem(Rez.Strings.NotifEnabled, null, NOTIF_ON, Store.notifOn, null));
        // Pace mode (0.6.0): fixed sub-label explaining the effect; the switch shows the state.
        addItem(new WatchUi.ToggleMenuItem(Rez.Strings.NotifPace, Rez.Strings.NotifPaceSub, NOTIF_PACE, Store.pace, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NotifMode, NotifFmt.modeName(Store.notifMode), NOTIF_MODE, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NotifStart, NotifFmt.time(Store.effStart(), false), NOTIF_START, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NotifEnd, NotifFmt.time(Store.effEnd(), false), NOTIF_END, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NotifInterval, NotifFmt.interval(Store.intervalMin()), NOTIF_INTERVAL, null));
        setFocus(0);
    }

    // Back from a submenu or picker: sub-labels follow the mode and the values.
    function onShow() as Void {
        Menu2.onShow();
        refresh(NOTIF_MODE, NotifFmt.modeName(Store.notifMode));
        refresh(NOTIF_START, NotifFmt.time(Store.effStart(), false));
        refresh(NOTIF_END, NotifFmt.time(Store.effEnd(), false));
        refresh(NOTIF_INTERVAL, NotifFmt.interval(Store.intervalMin()));
    }

    private function refresh(id as NotifId, label as String) as Void {
        var i = findItemById(id);
        if (i >= 0) {
            MenuUtil.refresh(self, i, label);
        }
    }
}

class NotifDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == NOTIF_ON && item instanceof WatchUi.ToggleMenuItem) {
            Store.setNotifOn(item.isEnabled());
        } else if (id == NOTIF_PACE && item instanceof WatchUi.ToggleMenuItem) {
            Store.setPace(item.isEnabled());
        } else if (id == NOTIF_MODE) {
            openModeMenu();
        } else if (id == NOTIF_START) {
            GoalPickerView.open(PICK_START);
        } else if (id == NOTIF_END) {
            GoalPickerView.open(PICK_END);
        } else if (id == NOTIF_INTERVAL) {
            openIntervalMenu();
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    private function openModeMenu() as Void {
        var menu = new WatchUi.Menu2({ :title => Rez.Strings.NotifMode });
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.NotifModeStd,
            NotifFmt.range(Reminder.STD_START, Reminder.STD_END, Reminder.STD_INTERVAL), Reminder.MODE_STD, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.NotifModeCustom,
            NotifFmt.range(Store.notifStart, Store.notifEnd, Store.notifInterval), Reminder.MODE_CUSTOM, null));
        menu.setFocus(Store.notifMode == Reminder.MODE_CUSTOM ? 1 : 0);
        WatchUi.pushView(menu, new NotifChoiceDelegate(false), WatchUi.SLIDE_LEFT);
    }

    private function openIntervalMenu() as Void {
        var menu = new WatchUi.Menu2({ :title => Rez.Strings.NotifInterval });
        var focus = 0;
        for (var i = 0; i < NotifFmt.INTERVALS.size(); i++) {
            var m = NotifFmt.INTERVALS[i];
            menu.addItem(new WatchUi.MenuItem(NotifFmt.interval(m), null, m, null));
            if (m == Store.intervalMin()) {
                focus = i;
            }
        }
        menu.setFocus(focus);
        WatchUi.pushView(menu, new NotifChoiceDelegate(true), WatchUi.SLIDE_LEFT);
    }
}

// Mode or interval submenu: choosing saves and returns; BACK returns unchanged.
class NotifChoiceDelegate extends WatchUi.Menu2InputDelegate {

    private var _interval as Boolean;

    function initialize(interval as Boolean) {
        Menu2InputDelegate.initialize();
        _interval = interval;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id instanceof Number) {
            if (_interval) {
                Store.setNotifInterval(id);
            } else {
                Store.setNotifMode(id);
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
