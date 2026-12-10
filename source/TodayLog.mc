import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// "Today" list (spec 12): every entry of today with its time, newest first; any of
// them can be deleted (Confirmation). The part of the total not in the log shows as
// "Earlier" (not deletable). Texts are built when the list is (re)built, not per draw.
module TodayLog {

    const ID_BEFORE = -1;
    const ID_EMPTY = -2;
    // Menu title limit in characters (CLAUDE.md: <= 12 on the small screens).
    const TITLE_SMALL = 12;
    const TITLE_LARGE = 18;

    function open() as Void {
        var menu = new TodayLogMenu();
        WatchUi.pushView(menu, new TodayLogDelegate(menu), WatchUi.SLIDE_LEFT);
    }

    // Time of an entry in the watch format; unknown (migrated) -> "--:--".
    function time(minute as Number) as String {
        return (minute >= WaterLogic.LOG_UNKNOWN) ? "--:--" : NotifFmt.time(minute, false);
    }

    // List title: "Today · 1250 ml" when it fits the title limit of the screen, else "Today".
    function title() as String {
        var t = WatchUi.loadResource(Rez.Strings.LogTitle) as String;
        var full = t + " · " + Units.vol(Store.total);
        var max = Ui.large(System.getDeviceSettings().screenWidth) ? TITLE_LARGE : TITLE_SMALL;
        return (Store.total > 0 && full.length() <= max) ? full : t;
    }

    // Sub-label of "Today" in the Add water menu: "+250 ml 14:05", "Earlier" or "No entries".
    function summary() as String {
        Store.refreshDay();
        var e = Store.lastEntry();
        if (e >= 0) {
            return "+" + Units.vol(WaterLogic.logMl(e)) + " " + time(WaterLogic.logMin(e));
        }
        return WatchUi.loadResource(Store.before() > 0 ? Rez.Strings.LogBefore : Rez.Strings.LogEmpty) as String;
    }
}

class TodayLogMenu extends WatchUi.Menu2 {

    private var _count as Number = 0;
    private var _built as Boolean = false;
    var closeOnShow as Boolean = false;     // day turned / entry gone while confirming

    function initialize() {
        Store.refreshDay();
        Menu2.initialize({ :title => TodayLog.title() });
        build(0);
    }

    // Items: entries newest first, then "Earlier"; a single "No entries" when both are empty.
    function build(focus as Number) as Void {
        for (var i = _count - 1; i >= 0; i--) {
            deleteItem(i);
        }
        var log = Store.log;
        var n = log.size();
        for (var i = n - 1; i >= 0; i--) {
            var e = log[i];
            addItem(new WatchUi.MenuItem(Units.vol(WaterLogic.logMl(e)),
                TodayLog.time(WaterLogic.logMin(e)), e, null));
        }
        _count = n;
        var b = Store.before();
        if (b > 0) {
            addItem(new WatchUi.MenuItem(Units.vol(b), Rez.Strings.LogBefore, TodayLog.ID_BEFORE, null));
            _count++;
        } else if (n == 0) {
            addItem(new WatchUi.MenuItem(Rez.Strings.LogEmpty, null, TodayLog.ID_EMPTY, null));
            _count++;
        }
        // Focus stays among the deletable entries when there are any.
        if (focus >= n) {
            focus = n - 1;
        }
        // First build: the default focus (item 1) keeps the title visible (MenuUtil.focus).
        if (_built || focus > 0) {
            setFocus(focus < 0 ? 0 : focus);
        }
        _built = true;
    }

    function onShow() as Void {
        Menu2.onShow();
        if (closeOnShow) {
            closeOnShow = false;
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}

class TodayLogDelegate extends WatchUi.Menu2InputDelegate {

    private var _menu as TodayLogMenu;

    function initialize(menu as TodayLogMenu) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == TodayLog.ID_EMPTY) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return;
        }
        if (!(id instanceof Number) || id < 0) {
            return;     // "Earlier": nothing to do
        }
        var menu = _menu;
        var msg = Lang.format(WatchUi.loadResource(Rez.Strings.ConfirmLogDelete) as String,
            [Units.vol(WaterLogic.logMl(id)), TodayLog.time(WaterLogic.logMin(id))]);
        WatchUi.pushView(new WatchUi.Confirmation(msg),
            new LogDeleteDelegate(menu, id, menu.findItemById(id)), WatchUi.SLIDE_IMMEDIATE);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Yes: deletes the entry and rebuilds the list in place, focus on the entry that took
// its place (the next older one; the previous one if it was the last).
class LogDeleteDelegate extends WatchUi.ConfirmationDelegate {

    private var _menu as TodayLogMenu;
    private var _entry as Number;
    private var _index as Number;

    function initialize(menu as TodayLogMenu, entry as Number, index as Number) {
        ConfirmationDelegate.initialize();
        _menu = menu;
        _entry = entry;
        _index = index;
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            if (Store.deleteEntry(_entry) > 0) {
                _menu.setTitle(TodayLog.title());
                _menu.build(_index);
            } else {
                _menu.closeOnShow = true;   // day turned or entry gone: nothing deleted, close
            }
        }
        return true;    // the system pops the confirmation
    }
}
