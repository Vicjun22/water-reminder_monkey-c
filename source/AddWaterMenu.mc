import Toybox.Lang;
import Toybox.WatchUi;

// Add water (spec 02, 1.1.0): native Menu2, item id = amount in ml.
// 1st item (focus) = favorite bottle; quick amounts (spec 13) ascending without the
// favorite; Custom; Today (spec 12, always the last item). Opens always (no cap).
class AddWaterMenu extends WatchUi.Menu2 {

    static const ADD_CUSTOM = -1;
    static const ADD_TODAY = -2;

    static function open() as Void {
        WatchUi.pushView(new AddWaterMenu(), new AddWaterDelegate(), WatchUi.SLIDE_LEFT);
    }

    private var _shown as Boolean = false;

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.AddWaterTitle });
        var fav = Store.bottle;
        var favNum = Units.volNum(fav);
        var hint = Lang.format(WatchUi.loadResource(Rez.Strings.HintHold) as String, [Units.vol(fav)]);
        var footer = WatchUi.Menu2 has :setFooter;
        // Without a footer, the hold tip goes in the favorite's sub-label (spec 02 fallback).
        addItem(new WatchUi.MenuItem(Units.vol(fav),
            footer ? WatchUi.loadResource(Rez.Strings.AddFavSub) as String : hint, fav, null));
        // Ascending; values that show the same after rounding (custom ml list in oz) once.
        var quick = Store.quick();
        var shown = favNum;
        var prev = -1;
        for (var i = 0; i < quick.size(); i++) {
            var ml = quick[i];
            var n = Units.volNum(ml);
            if (n != shown && n != prev) {
                addItem(new WatchUi.MenuItem(Units.vol(ml), null, ml, null));
                prev = n;
            }
        }
        addItem(new WatchUi.MenuItem(Rez.Strings.AddCustom, null, ADD_CUSTOM, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.LogTitle, TodayLog.summary(), ADD_TODAY, null));
        if (footer) {
            setFooter(hint);
        }
    }

    // Back from the Today list: its sub-label follows the newest entry.
    function onShow() as Void {
        Menu2.onShow();
        if (!_shown) {
            _shown = true;
            return;
        }
        var i = findItemById(ADD_TODAY);
        if (i >= 0) {
            MenuUtil.refresh(self, i, TodayLog.summary());
        }
    }
}

class AddWaterDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == AddWaterMenu.ADD_CUSTOM) {
            GoalPickerView.open(PICK_AMOUNT);
            return;
        }
        if (id == AddWaterMenu.ADD_TODAY) {
            TodayLog.open();
            return;
        }
        if (id instanceof Number && id > 0) {
            Feedback.addFromMenu(id);
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
