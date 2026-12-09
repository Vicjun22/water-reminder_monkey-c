import Toybox.Lang;
import Toybox.WatchUi;

enum OptionId {
    OPT_GOAL,
    OPT_ACHIEVEMENTS,
    OPT_SETTINGS,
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

    function streakLabel() as String {
        var n = Store.currentStreak();
        if (n == 1) {
            return WatchUi.loadResource(Rez.Strings.StreakDaysOne) as String;
        }
        return Lang.format(WatchUi.loadResource(Rez.Strings.StreakDaysMany) as String, [n]);
    }

    // Saved weight, or empty when none was saved yet (spec 03).
    function weightLabel() as String {
        return Store.weightSaved ? Units.weight(Store.weight) : "";
    }
}

// Options (spec 03): Goal, Achievements, Settings. Sub-labels show the goal and the
// streak and are refreshed every time the menu is shown.
class OptionsMenu extends WatchUi.Menu2 {

    static function open() as Void {
        WatchUi.pushView(new OptionsMenu(), new OptionsDelegate(), WatchUi.SLIDE_LEFT);
    }

    // Sub-labels were just built in initialize: skip the first refresh.
    private var _shown as Boolean = false;

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.OptionsTitle });
        addItem(new WatchUi.MenuItem(Rez.Strings.OptGoal, Units.vol(Store.goal), OPT_GOAL, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.OptAchievements, MenuUtil.streakLabel(), OPT_ACHIEVEMENTS, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.OptSettings, null, OPT_SETTINGS, null));
        setFocus(0);
    }

    function onShow() as Void {
        Menu2.onShow();
        if (!_shown) {
            _shown = true;
            return;
        }
        MenuUtil.refresh(self, 0, Units.vol(Store.goal));
        MenuUtil.refresh(self, 1, MenuUtil.streakLabel());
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
        setFocus(0);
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

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == OPT_GOAL) {
            WatchUi.pushView(new GoalMenu(), new OptionsDelegate(), WatchUi.SLIDE_LEFT);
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
