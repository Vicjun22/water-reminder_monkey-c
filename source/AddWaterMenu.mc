import Toybox.Lang;
import Toybox.WatchUi;

// Add water (spec 02): native Menu2, item id = amount in ml.
// 1st item (focus) = favorite bottle; quick amounts without the favorite;
// Custom; Undo (only when today has an undoable addition). Opens always (no cap).
module AddWaterMenu {

    const ADD_CUSTOM = -1;
    const ADD_UNDO = -2;

    function open() as Void {
        var fav = Store.bottle;
        var favNum = Units.volNum(fav);
        var hint = Lang.format(WatchUi.loadResource(Rez.Strings.HintHold) as String, [Units.vol(fav)]);
        var footer = WatchUi.Menu2 has :setFooter;
        var menu = new WatchUi.Menu2({ :title => Rez.Strings.AddWaterTitle });
        // Without a footer, the hold tip goes in the favorite's sub-label (spec 02 fallback).
        menu.addItem(new WatchUi.MenuItem(Units.vol(fav),
            footer ? WatchUi.loadResource(Rez.Strings.AddFavSub) as String : hint, fav, null));
        // 2nd: the common size (250 ml / 8 oz) unless it is the favorite; then the rest.
        var common = Units.imp ? Reminder.ozToMl(Units.COMMON_OZ) : Units.COMMON_ML;
        var commonNum = Units.volNum(common);
        if (commonNum != favNum) {
            menu.addItem(new WatchUi.MenuItem(Units.vol(common), null, common, null));
        }
        var quick = Units.quickMl();
        for (var i = 0; i < quick.size(); i++) {
            var ml = quick[i];
            var n = Units.volNum(ml);
            if (n != favNum && n != commonNum) {
                menu.addItem(new WatchUi.MenuItem(Units.vol(ml), null, ml, null));
            }
        }
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.AddCustom, null, ADD_CUSTOM, null));
        var last = Store.undoPeek();
        if (last > 0) {
            menu.addItem(new WatchUi.MenuItem(Rez.Strings.AddUndo, "+" + Units.vol(last), ADD_UNDO, null));
        }
        if (footer) {
            menu.setFooter(hint);
        }
        menu.setFocus(0);
        WatchUi.pushView(menu, new AddWaterDelegate(), WatchUi.SLIDE_LEFT);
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
        if (id == AddWaterMenu.ADD_UNDO) {
            Feedback.undoFromMenu();
        } else if (id instanceof Number && id > 0) {
            Feedback.addFromMenu(id);
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
