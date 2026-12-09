import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Achievements (spec 08, v0.5.0): two pages in one View, no timer.
// Page 1: current streak (big) and best streak. Page 2: last 7 days (today on the right).
// Page dots on the side of the page buttons (Caps.DOTS_LEFT, by build configuration).
// Redrawn only on show and when the page changes.
class AchievementsView extends WatchUi.View {

    static function open() as Void {
        var view = new AchievementsView();
        WatchUi.pushView(view, new AchievementsDelegate(view), WatchUi.SLIDE_LEFT);
    }

    private var _page as Number = 1;

    private var _sTitle as String;
    private var _sWeek as String;
    private var _sBest as String;
    private var _sDayOne as String;
    private var _sDayMany as String;
    private var _sLetters as String;
    private var _sDaysOne as String;
    private var _sDaysMany as String;

    // Built in onShow (dates and texts once per show, not per draw).
    private var _cur as Number = 0;
    private var _bestLine as String = "";
    private var _dow as Number = 0;         // 0 = Sunday

    function initialize() {
        View.initialize();
        _sTitle = WatchUi.loadResource(Rez.Strings.OptAchievements) as String;
        _sWeek = WatchUi.loadResource(Rez.Strings.AchWeekTitle) as String;
        _sBest = WatchUi.loadResource(Rez.Strings.AchBestLine) as String;
        _sDayOne = WatchUi.loadResource(Rez.Strings.UnitDayOne) as String;
        _sDayMany = WatchUi.loadResource(Rez.Strings.UnitDayMany) as String;
        _sLetters = WatchUi.loadResource(Rez.Strings.WeekdayLetters) as String;
        _sDaysOne = WatchUi.loadResource(Rez.Strings.StreakDaysOne) as String;
        _sDaysMany = WatchUi.loadResource(Rez.Strings.StreakDaysMany) as String;
    }

    function onShow() as Void {
        Store.refreshDay();     // a day may have turned while a menu was open
        _cur = Store.currentStreak();
        var best = Store.best;
        _bestLine = Lang.format(_sBest, [(best == 1) ? _sDaysOne : Lang.format(_sDaysMany, [best])]);
        _dow = (Gregorian.info(Time.now(), Time.FORMAT_SHORT).day_of_week as Number) - 1;
    }

    static const PAGES = 2;

    // Page change; redraw only if it changed.
    function setPage(p as Number) as Void {
        if (p != _page && p >= 1 && p <= PAGES) {
            _page = p;
            WatchUi.requestUpdate();
        }
    }

    // Infinite scroll (user request): the last page wraps to the first and back.
    function nextPage() as Void {
        setPage(_page % PAGES + 1);
    }

    function prevPage() as Void {
        setPage((_page + PAGES - 2) % PAGES + 1);
    }

    function togglePage() as Void {
        nextPage();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Ui.BG, Ui.BG);
        dc.clear();
        Ui.antiAlias(dc);
        var small = Ui.titleFont(dc);
        if (_page == 1) {
            drawStreaks(dc, w, h, small);
        } else {
            Ui.drawFit(dc, w / 2, Ui.pct(h, 0.14), _sWeek, small, Ui.pct(w, 0.50), Ui.TEXT_2);
            drawWeek(dc, w, h, small);
        }
        drawDots(dc, w, h);
    }

    // Two vertical dots at 7% / 93% of the width around y = 50%.
    private function drawDots(dc as Graphics.Dc, w as Number, h as Number) as Void {
        var x = Ui.pct(w, Caps.DOTS_LEFT ? 0.07 : 0.93);
        var r = Ui.pct(w, 0.012);
        if (r < 3) {
            r = 3;
        }
        var dy = Ui.pct(h, 0.0225);
        dc.setColor(_page == 1 ? Ui.TEXT : Ui.TRACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, h / 2 - dy, r);
        dc.setColor(_page == 2 ? Ui.TEXT : Ui.TRACK, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, h / 2 + dy, r);
    }

    // Page 1: title 14%, flame + number 42% (NUMBER_HOT -> MEDIUM -> MILD), unit 60%, best 75%.
    private function drawStreaks(dc as Graphics.Dc, w as Number, h as Number,
            small as Graphics.FontDefinition) as Void {
        var cx = w / 2;
        var cur = _cur;
        Ui.drawFit(dc, cx, Ui.pct(h, 0.14), _sTitle, small, Ui.pct(w, 0.50), Ui.TEXT_2);

        var num = cur.toString();
        var maxW = Ui.pct(w, 0.76);
        var fonts = [Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD];
        var f = Graphics.FONT_NUMBER_MILD;
        var numW = 0;
        var flameH = 0.0;
        var gap = 0;
        var flameW = 0;
        for (var i = 0; i < fonts.size(); i++) {
            f = fonts[i];
            numW = dc.getTextWidthInPixels(num, f);
            flameH = dc.getFontHeight(f) * 0.7;
            gap = Ui.pct(w, 0.03);
            flameW = (flameH * 0.7).toNumber();
            if (flameW + gap + numW <= maxW) {
                break;
            }
        }
        var cy = Ui.pct(h, 0.42);
        var x = cx - (flameW + gap + numW) / 2;
        Ui.drawFlame(dc, x + flameW / 2, cy + (flameH / 2).toNumber(), flameH);
        dc.setColor(Ui.STREAK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + flameW + gap, cy, f, num, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        Ui.drawFit(dc, cx, Ui.pct(h, 0.60), (cur == 1) ? _sDayOne : _sDayMany,
            Graphics.FONT_SMALL, Ui.pct(w, 0.60), Ui.TEXT_2);
        Ui.drawFit(dc, cx, Ui.pct(h, 0.75), _bestLine, Graphics.FONT_TINY, Ui.pct(w, 0.75),
            (cur == Store.best && cur > 0) ? Ui.STREAK : Ui.TEXT_2);
    }

    // Page 2: 7 columns of 10% centered at 20%..80%; bars 30-68%; letters 75%; today mark 81%.
    private function drawWeek(dc as Graphics.Dc, w as Number, h as Number,
            font as Graphics.FontDefinition) as Void {
        var hist = Store.history;
        var n = WaterLogic.HIST_SIZE;
        var base = Ui.pct(h, 0.68);
        var maxH = Ui.pct(h, 0.38);
        var bw = Ui.pct(w, 0.07);
        var dow = _dow;
        var yL = Ui.pct(h, 0.75);
        for (var i = 0; i < n; i++) {
            var today = (i == n - 1);
            var p = today ? WaterLogic.percent(Store.total, Store.dayGoal()) : hist[i + 1];
            var x = Ui.pct(w, 0.20 + 0.10 * i);
            var met = p >= 100;
            if (p > 0) {
                var bh = met ? maxH : (maxH * p) / 100;
                if (bh < 2) {
                    bh = 2;
                }
                var col = met ? Ui.SUCCESS : (today ? Ui.WATER : Ui.TEXT_2);
                dc.setColor(col, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x - bw / 2, base - bh, bw, bh);
            }
            var k = (dow - (n - 1 - i) + 14) % 7;
            var letterCol = today ? Ui.TEXT : (p == WaterLogic.HIST_NONE ? Ui.TRACK : Ui.TEXT_2);
            dc.setColor(letterCol, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, yL, font, _sLetters.substring(k, k + 1) as String, Ui.CENTER);
            if (today) {
                var mh = Ui.pct(h, 0.01);
                if (mh < 2) {
                    mh = 2;
                }
                var mw = Ui.pct(w, 0.04);
                dc.setColor(Ui.WATER, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x - mw / 2, Ui.pct(h, 0.81), mw, mh);
            }
        }
        dc.setColor(Ui.TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(Ui.pct(w, 0.14), base, Ui.pct(w, 0.86), base);
    }
}

// Pages (spec 08): DOWN / swipe up -> 2; UP / swipe down -> 1 (no wrap);
// START / tap toggle; BACK leaves from any page; MENU and hold consumed.
class AchievementsDelegate extends WatchUi.BehaviorDelegate {

    private var _view as AchievementsView;

    function initialize(view as AchievementsView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onNextPage() as Boolean {
        _view.nextPage();
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.prevPage();
        return true;
    }

    // START toggles. On touch screens a tap may also arrive here: onTap toggles once.
    function onSelect() as Boolean {
        if (System.getDeviceSettings().isTouchScreen) {
            return false;   // let onTap handle a tap; START still toggles via onKey below
        }
        _view.togglePage();
        return true;
    }

    // START on touch watches: the key event toggles (onSelect left to taps).
    function onKey(evt as WatchUi.KeyEvent) as Boolean {
        if (evt.getKey() == WatchUi.KEY_ENTER && System.getDeviceSettings().isTouchScreen) {
            _view.togglePage();
            return true;
        }
        return false;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        _view.togglePage();
        return true;
    }

    function onHold(evt as WatchUi.ClickEvent) as Boolean {
        return true;
    }

    function onMenu() as Boolean {
        return true;
    }
}
