import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

enum NotifId {
    NOTIF_ON,
    NOTIF_PAUSE,
    NOTIF_PACE,
    NOTIF_MODE,
    NOTIF_START,
    NOTIF_END,
    NOTIF_INTERVAL,
    NOTIF_DAYS,
    NOTIF_WRIST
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

    // Active days summary: "Every day", "Weekdays", "Weekends" or "4 days".
    function daysLabel(mask as Number) as String {
        if (mask == Reminder.DAYS_ALL) {
            return WatchUi.loadResource(Rez.Strings.DaysAll) as String;
        }
        if (mask == Reminder.DAYS_WEEKDAYS) {
            return WatchUi.loadResource(Rez.Strings.DaysWeekdays) as String;
        }
        if (mask == Reminder.DAYS_WEEKEND) {
            return WatchUi.loadResource(Rez.Strings.DaysWeekend) as String;
        }
        var n = 0;
        for (var i = 0; i < 7; i++) {
            n += (mask >> i) & 1;
        }
        return Units.days(n);
    }

    // First day of the week of the watch (0 = Sunday), Sunday if unknown (same rule as 08).
    function firstDay() as Number {
        var ds = System.getDeviceSettings();
        if (ds has :firstDayOfWeek) {
            var f = ds.firstDayOfWeek;
            if (f instanceof Number && f >= 1 && f <= 7) {
                return f - 1;      // Gregorian: 1 = Sunday
            }
        }
        return 0;
    }

    // Name of a weekday (0 = Sunday) from the system, in the watch language.
    function dayName(k as Number) as String {
        var today = Store.today();
        var off = (k - Reminder.weekday(today) + 7) % 7;
        // Noon of that day: never on the wrong side of a DST change.
        var m = new Time.Moment(Time.today().value() + 43200 + off * 86400);
        return Gregorian.info(m, Time.FORMAT_LONG).day_of_week as String;
    }

    function modeName(mode as Number) as String {
        return WatchUi.loadResource(mode == Reminder.MODE_CUSTOM ? Rez.Strings.NotifModeCustom : Rez.Strings.NotifModeStd) as String;
    }
}

// Reminders menu: Enabled, Pause today (1.1.0), Pace mode, On wrist only (1.3.0),
// Schedule (mode), Start, End, Interval, Active days (1.1.0). Start / End / Interval are always visible with the
// schedule in effect; editing one of them switches the mode to Custom (beta review).
// Active days does not (valid in both modes).
class NotifMenu extends WatchUi.Menu2 {

    static function open() as Void {
        var menu = new NotifMenu();
        WatchUi.pushView(menu, new NotifDelegate(menu), WatchUi.SLIDE_LEFT);
    }

    private var _count as Number = 0;
    private var _withPause as Boolean = false;
    // App warning "No wrist HR" (spec 09, 1.3.0): no current HR and no valid sample in the
    // last 2 h (one sample per 1-2 min). Only on the app side (not in the background).
    private const NO_HR_S = 7200;
    private const SCAN_MAX = 150;
    private var _noHr as Boolean = false;   // checked once per opening and when turned on (audit P2-1)

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.NotifTitle });
        build();
    }

    // "Pause today" only while reminders are on (beta, 1.1.0): turning them on or off
    // rebuilds the list (Menu2 cannot insert in the middle), focus on "Enabled".
    function build() as Void {
        for (var i = _count - 1; i >= 0; i--) {
            deleteItem(i);
        }
        var rebuilt = _count > 0;
        _withPause = Store.notifOn;
        checkWrist();
        addItem(new WatchUi.ToggleMenuItem(Rez.Strings.NotifEnabled, null, NOTIF_ON, Store.notifOn, null));
        if (_withPause) {
            addItem(new WatchUi.ToggleMenuItem(Rez.Strings.NotifPause, MenuUtil.pauseSub(null), NOTIF_PAUSE,
                Store.paused(), null));
        }
        // Pace mode (0.6.0): fixed sub-label explaining the effect; the switch shows the state.
        addItem(new WatchUi.ToggleMenuItem(Rez.Strings.NotifPace, Rez.Strings.NotifPaceSub, NOTIF_PACE, Store.pace, null));
        // On wrist only (1.3.0): always visible; the sub-label warns when there is no wrist HR.
        addItem(new WatchUi.ToggleMenuItem(Rez.Strings.NotifWrist, wristSub(), NOTIF_WRIST, Store.wrist, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NotifMode, NotifFmt.modeName(Store.notifMode), NOTIF_MODE, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NotifStart, NotifFmt.time(Store.effStart(), false), NOTIF_START, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NotifEnd, NotifFmt.time(Store.effEnd(), false), NOTIF_END, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NotifInterval, NotifFmt.interval(Store.intervalMin()), NOTIF_INTERVAL, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NotifDays, NotifFmt.daysLabel(Store.daysMask), NOTIF_DAYS, null));
        _count = _withPause ? 9 : 8;
        if (rebuilt) {
            setFocus(0);
        }
    }

    // Reminders turned on / off: the pause item appears / goes.
    function syncOn() as Void {
        if (_withPause != Store.notifOn) {
            build();
            WatchUi.requestUpdate();
        }
    }

    // Back from a submenu or picker: sub-labels follow the mode and the values.
    function onShow() as Void {
        Menu2.onShow();
        refresh(NOTIF_MODE, NotifFmt.modeName(Store.notifMode));
        refresh(NOTIF_START, NotifFmt.time(Store.effStart(), false));
        refresh(NOTIF_END, NotifFmt.time(Store.effEnd(), false));
        refresh(NOTIF_INTERVAL, NotifFmt.interval(Store.intervalMin()));
        refresh(NOTIF_DAYS, NotifFmt.daysLabel(Store.daysMask));
        syncPause();
    }

    // Sub-label of "On wrist only" again when it is turned on / off. Returns the warning
    // state (toast when turning on).
    function syncWrist() as Boolean {
        checkWrist();
        refresh(NOTIF_WRIST, wristSub());
        return _noHr;
    }

    // "No wrist HR" only while the setting is on and no HR is seen (any doubt: no warning).
    private function checkWrist() as Void {
        _noHr = Store.wrist && !Wrist.seen(NO_HR_S, SCAN_MAX, Wrist.info());
    }

    private function wristSub() as String {
        return WatchUi.loadResource(_noHr ? Rez.Strings.NotifNoHr : Rez.Strings.NotifWristSub) as String;
    }

    // The pause toggle follows the store (turning reminders on clears it; midnight ends it).
    function syncPause() as Void {
        MenuUtil.syncPause(self, findItemById(NOTIF_PAUSE), null);
    }

    private function refresh(id as NotifId, label as String) as Void {
        var i = findItemById(id);
        if (i >= 0) {
            MenuUtil.refresh(self, i, label);
        }
    }
}

class NotifDelegate extends WatchUi.Menu2InputDelegate {

    private var _menu as NotifMenu;

    function initialize(menu as NotifMenu) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == NOTIF_ON && item instanceof WatchUi.ToggleMenuItem) {
            Store.setNotifOn(item.isEnabled());
            _menu.syncOn();
        } else if (id == NOTIF_PAUSE && item instanceof WatchUi.ToggleMenuItem) {
            Store.setPause(item.isEnabled());
            _menu.syncPause();
        } else if (id == NOTIF_DAYS) {
            openDaysMenu();
        } else if (id == NOTIF_PACE && item instanceof WatchUi.ToggleMenuItem) {
            Store.setPace(item.isEnabled());
        } else if (id == NOTIF_WRIST && item instanceof WatchUi.ToggleMenuItem) {
            // Stays on without HR (explicit choice; the sub-label explains); toast only now.
            Store.setWrist(item.isEnabled());
            if (_menu.syncWrist() && (WatchUi has :showToast)) {
                WatchUi.showToast(Rez.Strings.NotifNoHr, null);
            }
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

    // Active days (spec 09, 1.1.0): 7 checkboxes from the first day of the week.
    private function openDaysMenu() as Void {
        // CheckboxMenuItem only goes in a CheckboxMenu (a Menu2 throws, tester B1).
        var menu = new WatchUi.CheckboxMenu({ :title => Rez.Strings.NotifDays });
        var first = NotifFmt.firstDay();
        for (var c = 0; c < 7; c++) {
            var k = (first + c) % 7;
            menu.addItem(new WatchUi.CheckboxMenuItem(NotifFmt.dayName(k), null, k,
                ((Store.daysMask >> k) & 1) != 0, null));
        }
        WatchUi.pushView(menu, new DaysDelegate(), WatchUi.SLIDE_LEFT);
    }

    private function openModeMenu() as Void {
        var menu = new WatchUi.Menu2({ :title => Rez.Strings.NotifMode });
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.NotifModeStd,
            NotifFmt.range(Reminder.STD_START, Reminder.STD_END, Reminder.STD_INTERVAL), Reminder.MODE_STD, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.NotifModeCustom,
            NotifFmt.range(Store.notifStart, Store.notifEnd, Store.notifInterval), Reminder.MODE_CUSTOM, null));
        MenuUtil.focus(menu, Store.notifMode == Reminder.MODE_CUSTOM ? 1 : 0);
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
        MenuUtil.focus(menu, focus);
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

// Active days: each change is saved at once; unchecking the last day is refused.
class DaysDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    // The system has already toggled the checkbox when this is called.
    function onSelect(item as WatchUi.MenuItem) as Void {
        var k = item.getId();
        if (!(item instanceof WatchUi.CheckboxMenuItem) || !(k instanceof Number)) {
            return;
        }
        var bit = 1 << k;
        var mask = item.isChecked() ? (Store.daysMask | bit) : (Store.daysMask & ~bit);
        if (!Store.setDays(mask)) {
            // Never empty: check it again and say why (toast where available).
            item.setChecked(true);
            WatchUi.requestUpdate();
            if (WatchUi has :showToast) {
                WatchUi.showToast(Rez.Strings.NotifDaysMin, null);
            }
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    // "Done" of the CheckboxMenu (where the system shows one): every change is already saved.
    function onDone() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
