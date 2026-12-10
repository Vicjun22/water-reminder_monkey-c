import Toybox.Lang;
import Toybox.WatchUi;

enum SettingId {
    SET_NOTIF,
    SET_BOTTLE,
    SET_QUICK,
    SET_UNITS,
    SET_VIBRATION,
    SET_SOUNDS,
    SET_RESET,
    SET_VERSION
}

// Settings (spec 06): Reminders, My bottle, Amounts (1.1.0), Units, Vibration, Sounds
// (1.2.0, spec 14; only where the build supports it), Reset today, Version.
// "Reset streak" was removed (user decision); the stored streak data is untouched.
class SettingsMenu extends WatchUi.Menu2 {

    // App version (not translatable; the manifest has no version field).
    static const VERSION = "1.2.0";

    private var _fresh as Boolean = true;   // the first onShow follows initialize(): nothing to refresh

    static function open() as Void {
        WatchUi.pushView(new SettingsMenu(), new SettingsDelegate(), WatchUi.SLIDE_LEFT);
    }

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.SettingsTitle });
        addItem(new WatchUi.MenuItem(Rez.Strings.SetNotifications, notifLabel(), SET_NOTIF, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.SetBottle, Units.vol(Store.bottle), SET_BOTTLE, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.SetQuick, quickLabel(), SET_QUICK, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.SetUnits, unitsLabel(), SET_UNITS, null));
        addItem(new WatchUi.ToggleMenuItem(Rez.Strings.SetVibration, Rez.Strings.SetVibrationSub,
            SET_VIBRATION, Store.vibration, null));
        if (Caps.SOUNDS) {
            addItem(new WatchUi.MenuItem(Rez.Strings.SetSounds, SoundsMenu.summary(), SET_SOUNDS, null));
        }
        addItem(new WatchUi.MenuItem(Rez.Strings.SetResetToday, null, SET_RESET, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.SetVersion, VERSION, SET_VERSION, null));
    }

    // Back from Reminders / the bottle picker / Units / Sounds: refresh the sub-labels
    // (the bottle shows in the new unit right away).
    function onShow() as Void {
        Menu2.onShow();
        if (_fresh) {
            _fresh = false;     // sub-labels were just built by initialize()
            return;
        }
        MenuUtil.refresh(self, 0, notifLabel());
        MenuUtil.refresh(self, 1, Units.vol(Store.bottle));
        MenuUtil.refresh(self, 2, quickLabel());
        MenuUtil.refresh(self, 3, unitsLabel());
        if (Caps.SOUNDS) {
            MenuUtil.refresh(self, findItemById(SET_SOUNDS), SoundsMenu.summary());
        }
    }

    static function unitsLabel() as String {
        var u = Store.units;
        return WatchUi.loadResource(u == Reminder.UNITS_METRIC ? Rez.Strings.UnitsMetric
            : (u == Reminder.UNITS_IMPERIAL ? Rez.Strings.UnitsImperial : Rez.Strings.UnitsAuto)) as String;
    }

    private function notifLabel() as String {
        return WatchUi.loadResource(!Store.notifOn ? Rez.Strings.NotifStateOff
            : (Store.paused() ? Rez.Strings.NotifStatePaused : Rez.Strings.NotifStateOn)) as String;
    }

    // "Default" / "Custom" (spec 13).
    private function quickLabel() as String {
        return NotifFmt.modeName(Store.quickCustom() ? Reminder.MODE_CUSTOM : Reminder.MODE_STD);
    }
}

class SettingsDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == SET_NOTIF) {
            NotifMenu.open();
        } else if (id == SET_BOTTLE) {
            GoalPickerView.open(PICK_BOTTLE);
        } else if (id == SET_QUICK) {
            QuickMenu.open();
        } else if (id == SET_UNITS) {
            openUnits();
        } else if (id == SET_VIBRATION && item instanceof WatchUi.ToggleMenuItem) {
            Store.setVibration(item.isEnabled());
        } else if (id == SET_SOUNDS) {
            SoundsMenu.open();
        } else if (id == SET_RESET) {
            var dlg = new WatchUi.Confirmation(WatchUi.loadResource(Rez.Strings.ConfirmResetToday) as String);
            WatchUi.pushView(dlg, new ResetConfirmDelegate(), WatchUi.SLIDE_IMMEDIATE);
        }
        // SET_VERSION: no action
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    // Units (spec 06): single choice, focus on the current one; "Automatic" shows
    // what the watch uses now.
    private function openUnits() as Void {
        var metric = WatchUi.loadResource(Rez.Strings.UnitsMetricSub) as String;
        var imperial = WatchUi.loadResource(Rez.Strings.UnitsImperialSub) as String;
        var menu = new WatchUi.Menu2({ :title => Rez.Strings.UnitsTitle });
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.UnitsAuto,
            Reminder.deviceImperial() ? imperial : metric, Reminder.UNITS_AUTO, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.UnitsMetric, metric, Reminder.UNITS_METRIC, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.UnitsImperial, imperial, Reminder.UNITS_IMPERIAL, null));
        MenuUtil.focus(menu, Store.units);
        WatchUi.pushView(menu, new UnitsDelegate(), WatchUi.SLIDE_LEFT);
    }
}

// Choosing saves (only if different) and returns to Settings.
class UnitsDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id instanceof Number) {
            try {
                Store.setUnits(id);
            } catch (e) {
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class ResetConfirmDelegate extends WatchUi.ConfirmationDelegate {

    function initialize() {
        ConfirmationDelegate.initialize();
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            Store.resetToday();     // also empties the Today list (spec 06)
        }
        return true;    // the system pops the confirmation
    }
}
