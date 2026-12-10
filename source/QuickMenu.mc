import Toybox.Lang;
import Toybox.WatchUi;

// Amounts (spec 13): the 1-6 quick amounts of the Add water menu, ascending; Add (fewer
// than 6) and Use default (custom list only). Choosing a value opens Change / Remove.
class QuickMenu extends WatchUi.Menu2 {

    static const QUICK_ADD = -1;
    static const QUICK_RESET = -2;
    static const QUICK_EDIT = -3;
    static const QUICK_REMOVE = -4;

    // Set by the picker / action menu / reset: ml to focus when this menu shows again
    // (0 = first item); -1 = nothing changed.
    static var focusMl as Number = -1;

    static function open() as Void {
        var menu = new QuickMenu();
        WatchUi.pushView(menu, new QuickDelegate(), WatchUi.SLIDE_LEFT);
    }

    private var _count as Number = 0;
    private var _built as Boolean = false;

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.SetQuick });
        build(0);
    }

    function build(ml as Number) as Void {
        for (var i = _count - 1; i >= 0; i--) {
            deleteItem(i);
        }
        var list = Store.quick();
        var focus = 0;
        for (var i = 0; i < list.size(); i++) {
            addItem(new WatchUi.MenuItem(Units.vol(list[i]), null, list[i], null));
            if (list[i] == ml) {
                focus = i;
            }
        }
        _count = list.size();
        if (_count < Reminder.QUICK_N) {
            addItem(new WatchUi.MenuItem(Rez.Strings.QuickAdd, null, QUICK_ADD, null));
            _count++;
        }
        if (Store.quickCustom()) {
            addItem(new WatchUi.MenuItem(Rez.Strings.QuickReset, null, QUICK_RESET, null));
            _count++;
        }
        // First build: the default focus (item 1) keeps the title visible (MenuUtil.focus).
        if (_built || focus > 0) {
            setFocus(focus < 0 ? 0 : focus);
        }
        _built = true;
    }

    // Rebuilt only after a change (the list reorders); focus on the value edited / added.
    function onShow() as Void {
        Menu2.onShow();
        if (focusMl >= 0) {
            var ml = focusMl;
            focusMl = -1;
            build(ml);
        }
    }

    // Picker start for Add: the smallest grid value from 250 ml / 8 oz up that is not in
    // the list yet (going down if none is left above), in ml.
    static function addStart() as Number {
        var imp = Units.imp;
        var list = Store.quick();
        var step = imp ? Reminder.QUICK_OZ_STEP : Reminder.QUICK_STEP;
        var lo = imp ? Reminder.QUICK_OZ_MIN : Reminder.QUICK_MIN;
        var hi = imp ? Reminder.QUICK_OZ_MAX : Reminder.QUICK_MAX;
        var v = imp ? 8 : 250;
        for (var dir = 1; dir >= -1; dir -= 2) {
            for (var x = v; x >= lo && x <= hi; x += dir * step) {
                var used = false;
                for (var i = 0; i < list.size(); i++) {
                    if (Units.volNum(list[i]) == x) {
                        used = true;
                    }
                }
                if (!used) {
                    return Units.toMl(x);
                }
            }
        }
        return Units.toMl(v);
    }
}

class QuickDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == QuickMenu.QUICK_ADD) {
            GoalPickerView.openQuick(-1, QuickMenu.addStart());
        } else if (id == QuickMenu.QUICK_RESET) {
            WatchUi.pushView(new WatchUi.Confirmation(WatchUi.loadResource(Rez.Strings.ConfirmQuickReset) as String),
                new QuickResetDelegate(), WatchUi.SLIDE_IMMEDIATE);
        } else if (id instanceof Number && id > 0) {
            var menu = new WatchUi.Menu2({ :title => Units.vol(id) });
            menu.addItem(new WatchUi.MenuItem(Rez.Strings.QuickEdit, null, QuickMenu.QUICK_EDIT, null));
            if (Store.quick().size() >= 2) {
                menu.addItem(new WatchUi.MenuItem(Rez.Strings.QuickRemove, null, QuickMenu.QUICK_REMOVE, null));
            }
            WatchUi.pushView(menu, new QuickActionDelegate(id), WatchUi.SLIDE_LEFT);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Change (picker; confirming goes straight back to Amounts) or Remove (no confirmation).
class QuickActionDelegate extends WatchUi.Menu2InputDelegate {

    private var _ml as Number;

    function initialize(ml as Number) {
        Menu2InputDelegate.initialize();
        _ml = ml;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == QuickMenu.QUICK_EDIT) {
            GoalPickerView.openQuick(_ml, _ml);
        } else if (id == QuickMenu.QUICK_REMOVE) {
            // Focus on the value that takes its place (the next larger), else the last.
            var list = Store.quick();
            var i = list.indexOf(_ml);
            Store.removeQuick(_ml);
            var after = Store.quick();
            QuickMenu.focusMl = (i >= 0 && i < after.size()) ? after[i] : after[after.size() - 1];
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class QuickResetDelegate extends WatchUi.ConfirmationDelegate {

    function initialize() {
        ConfirmationDelegate.initialize();
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            Store.resetQuick();
            QuickMenu.focusMl = 0;      // default list, focus on item 1
        }
        return true;
    }
}
