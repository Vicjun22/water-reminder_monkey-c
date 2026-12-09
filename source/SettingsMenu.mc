import Toybox.Lang;
import Toybox.WatchUi;

enum SettingId {
    SET_NOTIF,
    SET_BOTTLE,
    SET_VIBRATION,
    SET_SOUNDS,
    SET_RESET,
    SET_VERSION
}

// Settings (spec 06): Reminders, My bottle, Vibration, App sounds (only where the
// build supports it), Reset today, Version. "Reset streak" was removed (user decision);
// the stored streak data is untouched.
class SettingsMenu extends WatchUi.Menu2 {

    // App version (not translatable; the manifest has no version field).
    static const VERSION = "0.4.2";

    static function open() as Void {
        WatchUi.pushView(new SettingsMenu(), new SettingsDelegate(), WatchUi.SLIDE_LEFT);
    }

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.SettingsTitle });
        addItem(new WatchUi.MenuItem(Rez.Strings.SetNotifications, notifLabel(), SET_NOTIF, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.SetBottle, Units.vol(Store.bottle), SET_BOTTLE, null));
        addItem(new WatchUi.ToggleMenuItem(Rez.Strings.SetVibration, Rez.Strings.SetVibrationSub,
            SET_VIBRATION, Store.vibration, null));
        if (Caps.SOUNDS) {
            addItem(new WatchUi.ToggleMenuItem(Rez.Strings.SetAppSounds, null, SET_SOUNDS, Store.sounds, null));
        }
        addItem(new WatchUi.MenuItem(Rez.Strings.SetResetToday, null, SET_RESET, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.SetVersion, VERSION, SET_VERSION, null));
        setFocus(0);
    }

    // Back from Reminders / the bottle picker: refresh On/Off and the bottle size.
    function onShow() as Void {
        Menu2.onShow();
        MenuUtil.refresh(self, 0, notifLabel());
        MenuUtil.refresh(self, 1, Units.vol(Store.bottle));
    }

    private function notifLabel() as String {
        return WatchUi.loadResource(Store.notifOn ? Rez.Strings.NotifStateOn : Rez.Strings.NotifStateOff) as String;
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
        } else if (id == SET_VIBRATION && item instanceof WatchUi.ToggleMenuItem) {
            Store.setVibration(item.isEnabled());
        } else if (id == SET_SOUNDS && item instanceof WatchUi.ToggleMenuItem) {
            Store.setSounds(item.isEnabled());
        } else if (id == SET_RESET) {
            var dlg = new WatchUi.Confirmation(WatchUi.loadResource(Rez.Strings.ConfirmResetToday) as String);
            WatchUi.pushView(dlg, new ResetConfirmDelegate(), WatchUi.SLIDE_IMMEDIATE);
        }
        // SET_VERSION: no action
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
            Store.resetToday();
        }
        return true;    // the system pops the confirmation
    }
}
