import Toybox.Lang;
import Toybox.WatchUi;

enum OptionId {
    OPT_GOAL,
    OPT_ACHIEVEMENTS,
    OPT_SETTINGS,
    OPT_PAUSE,
    GOAL_WEIGHT,
    GOAL_MANUAL,
    GOAL_SMART
}

// Sub-label refresh shared by the Options and Goal menus: only when the text changed.
module MenuUtil {

    function refresh(menu as WatchUi.Menu2, index as Number, label as String) as Void {
        var item = menu.getItem(index);
        if (item != null && !label.equals(item.getSubLabel())) {
            item.setSubLabel(label);
            menu.updateItem(item, index);
        }
    }

    // Initial focus only when it is not the first item: an explicit setFocus(0) makes
    // the vívoactive 6 / Venu 4 menus open scrolled, with the title and the first item
    // cut (simulator, v1.1.0). The first item has the focus by default.
    function focus(menu as WatchUi.Menu2, index as Number) as Void {
        if (index > 0) {
            menu.setFocus(index);
        }
    }

    function streakLabel() as String {
        return Units.days(Store.currentStreak());
    }

    // "Pause today" sub-label: "Until tomorrow" while paused, offSub otherwise.
    function pauseSub(offSub as ResourceId?) as String? {
        var id = Store.paused() ? Rez.Strings.NotifPauseSub : offSub;
        return (id != null) ? WatchUi.loadResource(id) as String : null;
    }

    // Toggle and sub-label of a "Pause today" item in line with the store.
    function syncPause(menu as WatchUi.Menu2, index as Number, offSub as ResourceId?) as Void {
        var item = (index >= 0) ? menu.getItem(index) : null;
        if (item instanceof WatchUi.ToggleMenuItem) {
            var on = Store.paused();
            var sub = pauseSub(offSub);
            var cur = item.getSubLabel();
            if (item.isEnabled() != on || (sub == null ? cur != null : !sub.equals(cur))) {
                item.setEnabled(on);
                item.setSubLabel(sub);
                menu.updateItem(item, index);
            }
        }
    }

    // Saved weight, or empty when none was saved yet (spec 03).
    function weightLabel() as String {
        return Store.weightSaved ? Units.weight(Store.weight) : "";
    }
}

// Options (spec 03): Goal, Achievements, Settings and, with reminders on and today an
// active day, Pause today (1.1.0). Sub-labels show the goal and the streak and are
// refreshed every time the menu is shown.
class OptionsMenu extends WatchUi.Menu2 {

    static function open() as Void {
        var menu = new OptionsMenu();
        WatchUi.pushView(menu, new OptionsDelegate(menu), WatchUi.SLIDE_LEFT);
    }

    // Sub-labels were just built in initialize: skip the first refresh.
    private var _shown as Boolean = false;

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.OptionsTitle });
        addItem(new WatchUi.MenuItem(Rez.Strings.OptGoal, Units.vol(Store.goal), OPT_GOAL, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.OptAchievements, MenuUtil.streakLabel(), OPT_ACHIEVEMENTS, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.OptSettings, null, OPT_SETTINGS, null));
        if (pauseVisible()) {
            addPause();
        }
    }

    // Only when there is something to pause: reminders on and today an active day.
    private function pauseVisible() as Boolean {
        return Store.notifOn && Store.todayActive();
    }

    private function addPause() as Void {
        addItem(new WatchUi.ToggleMenuItem(Rez.Strings.NotifPause,
            MenuUtil.pauseSub(Rez.Strings.SetNotifications), OPT_PAUSE, Store.paused(), null));
    }

    function onShow() as Void {
        Menu2.onShow();
        if (!_shown) {
            _shown = true;
            return;
        }
        MenuUtil.refresh(self, 0, Units.vol(Store.goal));
        MenuUtil.refresh(self, 1, MenuUtil.streakLabel());
        // Back from Settings: the pause item follows reminders on/off and the active days.
        var i = findItemById(OPT_PAUSE);
        if (!pauseVisible()) {
            if (i >= 0) {
                deleteItem(i);
            }
        } else if (i < 0) {
            addPause();
        } else {
            syncPause();
        }
    }

    function syncPause() as Void {
        MenuUtil.syncPause(self, findItemById(OPT_PAUSE), Rez.Strings.SetNotifications);
    }
}

// Goal submenu (spec 03): By weight, Manual, Smart goal (toggle, off by default).
class GoalMenu extends WatchUi.Menu2 {

    private var _shown as Boolean = false;

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.OptGoal });
        addItem(new WatchUi.MenuItem(Rez.Strings.GoalByWeight, MenuUtil.weightLabel(), GOAL_WEIGHT, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.GoalManual, Units.vol(Store.goal), GOAL_MANUAL, null));
        addItem(new WatchUi.ToggleMenuItem(Rez.Strings.SetSmartGoal, Rez.Strings.SetSmartGoalSub,
            GOAL_SMART, Store.smart, null));
    }

    function onShow() as Void {
        Menu2.onShow();
        if (!_shown) {
            _shown = true;
            return;
        }
        MenuUtil.refresh(self, 0, MenuUtil.weightLabel());
        MenuUtil.refresh(self, 1, Units.vol(Store.goal));
    }
}

class OptionsDelegate extends WatchUi.Menu2InputDelegate {

    private var _menu as OptionsMenu?;

    function initialize(menu as OptionsMenu?) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == OPT_GOAL) {
            WatchUi.pushView(new GoalMenu(), new OptionsDelegate(null), WatchUi.SLIDE_LEFT);
        } else if (id == GOAL_WEIGHT) {
            GoalPickerView.open(PICK_WEIGHT);
        } else if (id == GOAL_MANUAL) {
            GoalPickerView.open(PICK_GOAL);
        } else if (id == GOAL_SMART && item instanceof WatchUi.ToggleMenuItem) {
            try {
                Store.setSmart(item.isEnabled());
            } catch (e) {
                // Storage failure: the setting stays as shown in memory (audit I4).
            }
        } else if (id == OPT_PAUSE && item instanceof WatchUi.ToggleMenuItem) {
            Store.setPause(item.isEnabled());
            var m = _menu;
            if (m != null) {
                m.syncPause();
            }
        } else if (id == OPT_ACHIEVEMENTS) {
            AchievementsView.open();
        } else if (id == OPT_SETTINGS) {
            SettingsMenu.open();
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
