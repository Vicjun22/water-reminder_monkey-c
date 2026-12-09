import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Achievements (spec 08): current streak, best streak and the last 7 days
// (today on the right). Static, read-only, no timer: drawn on show only.
class AchievementsView extends WatchUi.View {

    static function open() as Void {
        WatchUi.pushView(new AchievementsView(), new AchievementsDelegate(), WatchUi.SLIDE_LEFT);
    }

    private var _sTitle as String;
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

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        dc.setColor(Ui.BG, Ui.BG);
        dc.clear();
        Ui.antiAlias(dc);

        var cur = _cur;
        var best = Store.best;
        var small = Ui.titleFont(dc);

        Ui.drawFit(dc, cx, Ui.pct(h, 0.13), _sTitle, small, Ui.pct(w, 0.50), Ui.TEXT_2);
        drawGroup(dc, cx, Ui.pct(h, 0.25), cur, Graphics.FONT_NUMBER_MILD, Ui.pct(w, 0.76), Ui.STREAK, true);

        Ui.drawFit(dc, cx, Ui.pct(h, 0.38), _bestLine, Graphics.FONT_TINY,
            Ui.pct(w, 0.90), (cur == best && cur > 0) ? Ui.STREAK : Ui.TEXT_2);

        drawWeek(dc, w, h, small);
    }

    // 7 columns of 9% from x = 18.5%; bars in y 48-72%; letters at 78%; today mark at 83%.
    private function drawWeek(dc as Graphics.Dc, w as Number, h as Number,
            font as Graphics.FontDefinition) as Void {
        var hist = Store.history;
        var n = WaterLogic.HIST_SIZE;
        var base = Ui.pct(h, 0.72);
        var maxH = Ui.pct(h, 0.24);
        var bw = Ui.pct(w, 0.06);
        var dow = _dow;
        var yL = Ui.pct(h, 0.78);
        for (var i = 0; i < n; i++) {
            var today = (i == n - 1);
            var p = today ? WaterLogic.percent(Store.total, Store.dayGoal()) : hist[i + 1];
            var x = Ui.pct(w, 0.23 + 0.09 * i);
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
                dc.fillRectangle(x - mw / 2, Ui.pct(h, 0.83), mw, mh);
            }
        }
        dc.setColor(Ui.TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(Ui.pct(w, 0.17), base, Ui.pct(w, 0.83), base);
    }

    // "[flame] number unit" centered on cx; the number font steps down if too wide.
    private function drawGroup(dc as Graphics.Dc, cx as Number, cy as Number, n as Number,
            font as Graphics.FontDefinition, maxW as Number, color as Number, flame as Boolean) as Void {
        var num = n.toString();
        var unit = (n == 1) ? _sDayOne : _sDayMany;
        var unitFont = Graphics.FONT_SMALL;
        var gap = dc.getTextWidthInPixels(" ", unitFont);
        var unitW = dc.getTextWidthInPixels(unit, unitFont);
        var f = font;
        var flameH = 0.0;
        var flameW = 0;
        var numW = 0;
        for (var step = 0; step < 3; step++) {
            numW = dc.getTextWidthInPixels(num, f);
            if (flame) {
                flameH = dc.getFontHeight(f) * 0.7;
                flameW = (flameH * 0.7).toNumber() + gap;
            }
            if (flameW + numW + gap + unitW <= maxW) {
                break;
            }
            f = (f == Graphics.FONT_NUMBER_MILD) ? Graphics.FONT_MEDIUM : Graphics.FONT_SMALL;
        }
        var x = cx - (flameW + numW + gap + unitW) / 2;
        var top = cy - dc.getFontHeight(f) / 2;
        var baseline = top + Graphics.getFontAscent(f);
        if (flame) {
            Ui.drawFlame(dc, x + (flameW - gap) / 2, cy + (flameH / 2).toNumber(), flameH);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + flameW, top, f, num, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(Ui.TEXT_2, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + flameW + numW + gap, baseline - Graphics.getFontAscent(unitFont), unitFont, unit,
            Graphics.TEXT_JUSTIFY_LEFT);
    }
}

// Only BACK (button or swipe right) returns to Options; everything else is consumed.
class AchievementsDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onSelect() as Boolean {
        return true;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        return true;
    }

    function onNextPage() as Boolean {
        return true;
    }

    function onPreviousPage() as Boolean {
        return true;
    }

    function onMenu() as Boolean {
        return true;
    }
}
