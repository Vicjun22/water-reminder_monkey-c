import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Achievements (spec 08, v0.6.0): five pages in one View, infinite scroll, no timer.
// 1 Streaks (+ "close to the record"), 2 Last 7 days (bars, dashed goal line, bar
// selection), 3 Last 30 days (calendar of dots), 4 Milestones (medals), 5 Stats.
// Every text and number is built in onShow; onUpdate only draws. Redrawn only on
// show, page change and selection change.
class AchievementsView extends WatchUi.View {

    static function open() as Void {
        var view = new AchievementsView();
        WatchUi.pushView(view, new AchievementsDelegate(view), WatchUi.SLIDE_LEFT);
    }

    static const PAGES = 5;
    static const WEEK = 7;
    static const MONTH = 30;
    // Page 2 geometry, shared by the drawing and the touch (barAt).
    static const COL_X0 = 0.20;     // center of the first column
    static const COL_W = 0.10;      // column width / spacing
    static const CHART_TOP = 0.26;  // touch zone of the chart
    static const CHART_BOTTOM = 0.80;

    private var _page as Number = 1;
    private var _sel as Number = -1;        // page 2: selected bar 0-6 (6 = today), -1 = none

    private var _sTitle as String;
    private var _sWeek as String;
    private var _sMonth as String;
    private var _sMedals as String;
    private var _sStats as String;
    private var _sLetters as String;
    private var _sUnitDay as String;
    private var _sUnitDays as String;

    // Page 1
    private var _cur as Number = 0;
    private var _bestLine as String = "";
    private var _bestHot as Boolean = false;
    private var _near as String? = null;
    // Pages 2 and 3: % of goal per day, index 0 = oldest, last = today (-1 = no data).
    private var _pct as Array<Number> = [] as Array<Number>;
    private var _wkLetter as Array<String> = [] as Array<String>;
    private var _wkDate as Array<String> = [] as Array<String>;
    private var _wkVal as Array<String> = [] as Array<String>;
    private var _wkCol as Array<Number> = [] as Array<Number>;
    private var _todayLine as String = "";  // page 2 without selection: "Today 1250 ml"
    private var _titleFont as Graphics.FontDefinition? = null;  // one size for every page title
    private var _hdr as Array<String> = [] as Array<String>;
    private var _colToday as Number = 6;
    // Page 4
    private var _medals as Number = 0;
    private var _volLabel as String = "";
    // Page 5: [avg, total, goal days, best day] texts and colors
    private var _stat as Array<String> = [] as Array<String>;
    private var _statCol as Array<Number> = [] as Array<Number>;
    private var _statLabel as Array<String> = [] as Array<String>;

    function initialize() {
        View.initialize();
        _sTitle = WatchUi.loadResource(Rez.Strings.OptAchievements) as String;
        _sWeek = WatchUi.loadResource(Rez.Strings.AchWeekTitle) as String;
        _sMonth = WatchUi.loadResource(Rez.Strings.AchMonthTitle) as String;
        _sMedals = WatchUi.loadResource(Rez.Strings.AchMedalsTitle) as String;
        _sStats = WatchUi.loadResource(Rez.Strings.AchStatsTitle) as String;
        _sLetters = WatchUi.loadResource(Rez.Strings.WeekdayLetters) as String;
        _sUnitDay = WatchUi.loadResource(Rez.Strings.UnitDayOne) as String;
        _sUnitDays = WatchUi.loadResource(Rez.Strings.UnitDayMany) as String;
    }

    function onShow() as Void {
        Store.refreshDay();     // a day may have turned while a menu was open
        var today = Store.day;
        var todayPct = WaterLogic.percent(Store.total, Store.dayGoal());
        var met = todayPct >= 100;

        // Page 1
        _cur = Store.currentStreak();
        var best = Store.best;
        _bestLine = Lang.format(WatchUi.loadResource(Rez.Strings.AchBestLine) as String, [Units.days(best)]);
        _bestHot = (_cur == best && _cur > 0);
        var n = WaterLogic.nearRecord(best, _cur, met);
        _near = (n == 0) ? null : ((n == 1) ? WatchUi.loadResource(Rez.Strings.AchNearOne) as String
            : Lang.format(WatchUi.loadResource(Rez.Strings.AchNearMany) as String, [n]));

        // 30 days of %, today last
        var hist = Store.history;
        var hs = WaterLogic.HIST_SIZE;
        _pct = new Array<Number>[MONTH];
        for (var j = 0; j < MONTH; j++) {
            var back = MONTH - 1 - j;
            _pct[j] = (back == 0) ? todayPct : hist[hs - back];
        }

        // Page 2: letters, dates and values of the 7 bars
        var fmtDate = WatchUi.loadResource(Rez.Strings.DateDM) as String;
        var sToday = WatchUi.loadResource(Rez.Strings.AchToday) as String;
        var sNoData = WatchUi.loadResource(Rez.Strings.AchNoData) as String;
        _wkLetter = new Array<String>[WEEK];
        _wkDate = new Array<String>[WEEK];
        _wkVal = new Array<String>[WEEK];
        _wkCol = new Array<Number>[WEEK];
        for (var i = 0; i < WEEK; i++) {
            var back = WEEK - 1 - i;
            var d = today - back;
            var k = Reminder.weekday(d);
            _wkLetter[i] = _sLetters.substring(k, k + 1) as String;
            var dt = WaterLogic.dateOf(d);
            _wkDate[i] = (back == 0) ? sToday : Lang.format(fmtDate, [dt[2], dt[1]]);
            var p = _pct[MONTH - 1 - back];
            var ml = (back == 0) ? Store.total : Store.histMl[hs - back];
            if (ml >= 0 && p >= 0) {
                _wkVal[i] = Units.vol(ml);
                _wkCol[i] = (p >= 100) ? Ui.SUCCESS : Ui.TEXT;
            } else if (p >= 0) {
                _wkVal[i] = p.toString() + "%";     // migrated day: only the % is known
                _wkCol[i] = Ui.TEXT_2;
            } else {
                _wkVal[i] = sNoData;
                _wkCol[i] = Ui.TRACK;
            }
        }
        _todayLine = sToday + " " + _wkVal[WEEK - 1];

        // Page 3: calendar aligned to the week; first day from the watch (same rule as
        // Active days).
        var first = NotifFmt.firstDay();
        _colToday = (Reminder.weekday(today) - first + 7) % 7;
        _hdr = new Array<String>[WEEK];
        for (var c = 0; c < WEEK; c++) {
            var k = (first + c) % 7;
            _hdr[c] = _sLetters.substring(k, k + 1) as String;
        }

        // Page 4
        _medals = Store.medals;
        _volLabel = Units.summary(WaterLogic.MEDAL_VOL_ML);

        // Page 5
        _statLabel = [
            WatchUi.loadResource(Rez.Strings.AchStatAvg) as String,
            WatchUi.loadResource(Rez.Strings.AchStatTotal) as String,
            WatchUi.loadResource(Rez.Strings.AchStatGoal) as String,
            WatchUi.loadResource(Rez.Strings.AchStatBest) as String
        ];
        _stat = new Array<String>[4];
        _statCol = [Ui.TEXT, Ui.TEXT, Ui.TEXT, Ui.TEXT];
        var avg = WaterLogic.avg7(Store.histMl);
        if (avg < 0) {
            _stat[0] = sNoData;
            _statCol[0] = Ui.TEXT_2;
        } else {
            _stat[0] = Units.summary(avg);
        }
        _stat[1] = Units.summary(Store.lifetimeNow());
        var gd = WaterLogic.goalDays(hist, todayPct);
        if (gd[1] == 0) {
            _stat[2] = sNoData;         // no day with data yet: not "0 of 0" (tester B4)
            _statCol[2] = Ui.TEXT_2;
        } else {
            _stat[2] = Lang.format(WatchUi.loadResource(Rez.Strings.AchGoalDaysVal) as String, [gd[0], gd[1]]);
        }
        var bdn = Store.bestDayNow();
        var bml = bdn[0];
        var bday = bdn[1];
        if (bml <= 0 || bday < 0) {
            _stat[3] = sNoData;
            _statCol[3] = Ui.TEXT_2;
        } else {
            var bd = WaterLogic.dateOf(bday);
            _stat[3] = Lang.format(WatchUi.loadResource(Rez.Strings.AchBestDayVal) as String,
                [Units.summary(bml), Lang.format(fmtDate, [bd[2], bd[1]])]);
        }
    }

    function page() as Number {
        return _page;
    }

    function selection() as Number {
        return _sel;
    }

    // Page change (always clears the selection); redraw only if something changed.
    function setPage(p as Number) as Void {
        if ((p != _page || _sel >= 0) && p >= 1 && p <= PAGES) {
            _page = p;
            _sel = -1;
            WatchUi.requestUpdate();
        }
    }

    // Infinite scroll: the last page wraps to the first and back.
    function nextPage() as Void {
        setPage(_page % PAGES + 1);
    }

    function prevPage() as Void {
        setPage((_page + PAGES - 2) % PAGES + 1);
    }

    // Page 2 selection: -1 = none, 0-6 (6 = today).
    function select(i as Number) as Void {
        if (i != _sel && i >= -1 && i < WEEK) {
            _sel = i;
            WatchUi.requestUpdate();
        }
    }

    // Selection moves are circular between the 7 bars.
    function moveSel(dir as Number) as Void {
        select((_sel + dir + WEEK) % WEEK);
    }

    // START: page 2 enters the selection (today), then walks to the left; on the
    // oldest bar it leaves the selection and goes to page 3. Other pages: next page.
    function startKey() as Void {
        if (_page != 2) {
            nextPage();
        } else if (_sel < 0) {
            select(WEEK - 1);
        } else if (_sel == 0) {
            nextPage();
        } else {
            select(_sel - 1);
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Ui.BG, Ui.BG);
        dc.clear();
        Ui.antiAlias(dc);
        var small = titleFont(dc, w);
        if (_page == 1) {
            drawStreaks(dc, w, h, small);
        } else if (_page == 2) {
            drawWeek(dc, w, h, small);
        } else if (_page == 3) {
            title(dc, w, h, _sMonth, small, Ui.TEXT_2);
            drawMonth(dc, w, h, small);
        } else if (_page == 4) {
            title(dc, w, h, _sMedals, small, Ui.TEXT_2);
            drawMedals(dc, w, h);
        } else {
            title(dc, w, h, _sStats, small, Ui.TEXT_2);
            drawStats(dc, w, h);
        }
        drawDots(dc, w, h);
    }

    private function title(dc as Graphics.Dc, w as Number, h as Number, text as String,
            font as Graphics.FontDefinition, col as Number) as Void {
        Ui.drawFit(dc, w / 2, Ui.pct(h, 0.14), text, font, Ui.pct(w, 0.50), col);
    }

    // Value font: TINY on 260, SMALL on the large screens.
    private function valueFont(w as Number) as Graphics.FontDefinition {
        return Ui.large(w) ? Graphics.FONT_SMALL : Graphics.FONT_TINY;
    }

    // Title font chosen once by the longest title, so it never changes size between
    // pages (tester B5): the design size, or XTINY if any title would not fit 50%.
    private function titleFont(dc as Graphics.Dc, w as Number) as Graphics.FontDefinition {
        var f = _titleFont;
        if (f == null) {
            f = Ui.titleFont(dc);
            var titles = [_sTitle, _sWeek, _sMonth, _sMedals, _sStats];
            for (var i = 0; i < titles.size(); i++) {
                if (dc.getTextWidthInPixels(titles[i], f) > Ui.pct(w, 0.50)) {
                    f = Graphics.FONT_XTINY;
                    break;
                }
            }
            _titleFont = f;
        }
        return f;
    }

    // Column of page 2 under (x, y), or -1 outside the chart (touch).
    function barAt(x as Number, y as Number, w as Number, h as Number) as Number {
        var x0 = w * (COL_X0 - COL_W / 2);
        if (x < x0 || x > w * (COL_X0 + COL_W * (WEEK - 0.5)) || y < h * CHART_TOP || y > h * CHART_BOTTOM) {
            return -1;
        }
        var col = ((x - x0) / (w * COL_W)).toNumber();
        return (col > WEEK - 1) ? WEEK - 1 : col;
    }

    // Five vertical dots at 7% / 93% of the width, 4.5% apart around y = 50%.
    private function drawDots(dc as Graphics.Dc, w as Number, h as Number) as Void {
        var x = Ui.pct(w, Caps.DOTS_LEFT ? 0.07 : 0.93);
        var r = Ui.pct(w, 0.012);
        if (r < 3) {
            r = 3;
        }
        for (var i = 1; i <= PAGES; i++) {
            dc.setColor(i == _page ? Ui.TEXT : Ui.TRACK, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, Ui.pct(h, 0.50 + (i - (PAGES + 1) / 2.0) * 0.045), r);
        }
    }

    // Page 1: title 14%, flame + number 38%, unit 57%, best 69%, "close to the record" 79%.
    private function drawStreaks(dc as Graphics.Dc, w as Number, h as Number,
            small as Graphics.FontDefinition) as Void {
        var cx = w / 2;
        var cur = _cur;
        title(dc, w, h, _sTitle, small, Ui.TEXT_2);

        var num = cur.toString();
        var maxW = Ui.pct(w, 0.76);
        var fonts = [Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD];
        var f = Graphics.FONT_NUMBER_MILD;
        var numW = 0;
        var flameH = 0.0;
        var gap = Ui.pct(w, 0.03);
        var flameW = 0;
        for (var i = 0; i < fonts.size(); i++) {
            f = fonts[i];
            numW = dc.getTextWidthInPixels(num, f);
            flameH = dc.getFontHeight(f) * 0.7;
            flameW = (flameH * 0.7).toNumber();
            if (flameW + gap + numW <= maxW) {
                break;
            }
        }
        var cy = Ui.pct(h, 0.38);
        var x = cx - (flameW + gap + numW) / 2;
        Ui.drawFlame(dc, x + flameW / 2, cy + (flameH / 2).toNumber(), flameH);
        dc.setColor(Ui.STREAK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + flameW + gap, cy, f, num, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        Ui.drawFit(dc, cx, Ui.pct(h, 0.57), (cur == 1) ? _sUnitDay : _sUnitDays,
            Graphics.FONT_SMALL, Ui.pct(w, 0.60), Ui.TEXT_2);
        Ui.drawFit(dc, cx, Ui.pct(h, 0.69), _bestLine, Graphics.FONT_TINY, Ui.pct(w, 0.75),
            _bestHot ? Ui.STREAK : Ui.TEXT_2);
        var near = _near;
        if (near != null) {
            Ui.drawFit(dc, cx, Ui.pct(h, 0.79), near, small, Ui.pct(w, 0.66), Ui.STREAK);
        }
    }

    // Page 2: 7 columns of 10% centered at 20%..80%; bars up to 150% of the goal between
    // 30% and 68%; dashed goal line; letters 75%; today / selection marks 81%.
    private function drawWeek(dc as Graphics.Dc, w as Number, h as Number,
            font as Graphics.FontDefinition) as Void {
        var cx = w / 2;
        var sel = _sel;
        if (sel < 0) {
            title(dc, w, h, _sWeek, font, Ui.TEXT_2);
            Ui.drawFit(dc, cx, Ui.pct(h, 0.23), _todayLine, valueFont(w), Ui.pct(w, 0.66), _wkCol[WEEK - 1]);
        } else {
            title(dc, w, h, _wkDate[sel], font, Ui.TEXT);
            Ui.drawFit(dc, cx, Ui.pct(h, 0.23), _wkVal[sel], valueFont(w), Ui.pct(w, 0.66), _wkCol[sel]);
        }
        var base = Ui.pct(h, 0.68);
        var maxH = Ui.pct(h, 0.38);
        var bw = Ui.pct(w, 0.07);
        var yL = Ui.pct(h, 0.75);
        var mh = Ui.pct(h, 0.01);
        if (mh < 2) {
            mh = 2;
        }
        var mw = Ui.pct(w, 0.04);
        for (var i = 0; i < WEEK; i++) {
            var today = (i == WEEK - 1);
            var p = _pct[MONTH - WEEK + i];
            var x = Ui.pct(w, COL_X0 + COL_W * i);
            var met = p >= 100;
            if (p > 0) {
                var bh = maxH * (p > 150 ? 150 : p) / 150;
                if (bh < 2) {
                    bh = 2;
                }
                dc.setColor(met ? Ui.SUCCESS : (today ? Ui.WATER : Ui.TEXT_2), Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x - bw / 2, base - bh, bw, bh);
            }
            var letterCol = (today || i == sel) ? Ui.TEXT : (p == WaterLogic.HIST_NONE ? Ui.TRACK : Ui.TEXT_2);
            dc.setColor(letterCol, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, yL, font, _wkLetter[i], Ui.CENTER);
            if (today || i == sel) {
                dc.setColor(today ? Ui.WATER : Ui.TEXT, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x - mw / 2, Ui.pct(h, 0.81), mw, mh);
            }
            if (i == sel) {
                var cw = Ui.pct(w, COL_W);
                var top = Ui.pct(h, 0.29);
                dc.setColor(Ui.TEXT, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(Ui.thinPen(w));
                dc.drawRectangle(x - cw / 2, top, cw, Ui.pct(h, 0.69) - top);
                dc.setPenWidth(1);
            }
        }
        var x0 = Ui.pct(w, 0.14);
        var x1 = Ui.pct(w, 0.86);
        dc.setColor(Ui.TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(x0, base, x1, base);
        // Goal (100%) line, dashed, drawn over the bars.
        var gy = base - maxH * 100 / 150;
        var dash = Ui.pct(w, 0.02);
        var gap = Ui.pct(w, 0.015);
        var pen = Ui.pct(w, 0.005);
        dc.setPenWidth(pen < 1 ? 1 : pen);
        dc.setColor(Ui.TEXT_2, Graphics.COLOR_TRANSPARENT);
        for (var x = x0; x < x1; x += dash + gap) {
            dc.drawLine(x, gy, (x + dash > x1) ? x1 : x + dash, gy);
        }
        dc.setPenWidth(1);
    }

    // Page 3: 7 columns (23%..77%), header 25%, 5 weeks at 34%..70%, today in the last row.
    private function drawMonth(dc as Graphics.Dc, w as Number, h as Number,
            font as Graphics.FontDefinition) as Void {
        var rd = Ui.pct(w, 0.025);
        for (var c = 0; c < WEEK; c++) {
            dc.setColor(c == _colToday ? Ui.TEXT : Ui.TEXT_2, Graphics.COLOR_TRANSPARENT);
            dc.drawText(Ui.pct(w, 0.23 + 0.09 * c), Ui.pct(h, 0.25), font, _hdr[c], Ui.CENTER);
        }
        for (var row = 0; row < 5; row++) {
            var y = Ui.pct(h, 0.34 + 0.09 * row);
            for (var c = 0; c < WEEK; c++) {
                var back = (4 - row) * 7 + (_colToday - c);
                if (back < 0 || back >= MONTH) {
                    continue;       // future or outside the history
                }
                var x = Ui.pct(w, 0.23 + 0.09 * c);
                var p = _pct[MONTH - 1 - back];
                if (p >= 100) {
                    dc.setColor(Ui.SUCCESS, Graphics.COLOR_TRANSPARENT);
                    dc.fillCircle(x, y, rd);
                } else if (p > 0) {
                    dc.setColor(back == 0 ? Ui.WATER : Ui.TEXT_2, Graphics.COLOR_TRANSPARENT);
                    dc.fillCircle(x, y, (rd * 0.6).toNumber());
                } else if (p == 0) {
                    // 0%: empty outline (a tiny disc read as noise)
                    dc.setColor(Ui.TRACK, Graphics.COLOR_TRANSPARENT);
                    dc.setPenWidth(1);
                    dc.drawCircle(x, y, (rd * 0.6).toNumber());
                }
                if (back == 0) {
                    dc.setColor(Ui.TEXT, Graphics.COLOR_TRANSPARENT);
                    dc.setPenWidth(Ui.thinPen(w));
                    dc.drawCircle(x, y, (rd * 1.45).toNumber());
                    dc.setPenWidth(1);
                }
            }
        }
    }

    // Page 4: streak medals (7 / 30 / 100 on the first row, 365 on the second), then the
    // volume medal (100 L). Positions per index; the volume medal is always the last one.
    static const MEDAL_X = [0.24, 0.50, 0.76, 0.37, 0.63];
    static const MEDAL_ROW1 = 3;    // medals on the first row

    private function drawMedals(dc as Graphics.Dc, w as Number, h as Number) as Void {
        var R = Ui.pct(w, 0.085);
        var font = valueFont(w);
        var nSeq = WaterLogic.MEDAL_DAYS.size();
        for (var i = 0; i <= nSeq; i++) {
            var row1 = i < MEDAL_ROW1;
            var x = Ui.pct(w, MEDAL_X[i] as Float);
            var y = Ui.pct(h, row1 ? 0.33 : 0.62);
            var label = _volLabel;
            if (i < nSeq) {
                var t = WaterLogic.MEDAL_DAYS[i].toString();
                var f = (dc.getTextWidthInPixels(t, font) > R * 3 / 2) ? Graphics.FONT_XTINY : font;
                Ui.drawMedal(dc, x, y, R, Ui.STREAK, t, f, (_medals & (1 << i)) != 0, false);
                label = _sUnitDays;
            } else {
                Ui.drawMedal(dc, x, y, R, Ui.WATER, null, font, (_medals & WaterLogic.MEDAL_VOL) != 0, true);
            }
            var lw = Ui.pct(w, row1 ? 0.24 : 0.26);
            if (i == nSeq && dc.getTextWidthInPixels(label, Graphics.FONT_XTINY) > lw) {
                // 218 px in oz: the number alone ("3381"); the unit is clear from the medal.
                label = Units.volNum(WaterLogic.MEDAL_VOL_ML).toString();
            }
            Ui.drawFit(dc, x, Ui.pct(h, row1 ? 0.46 : 0.75), label, Graphics.FONT_XTINY, lw, Ui.TEXT_2);
        }
    }

    // Page 5: three label / value rows, then the best day centered.
    private function drawStats(dc as Graphics.Dc, w as Number, h as Number) as Void {
        var xl = Ui.pct(w, 0.13);
        var xr = Ui.pct(w, 0.87);
        var maxW = Ui.pct(w, 0.74);
        var gap = Ui.pct(w, 0.03);
        var vc = Graphics.TEXT_JUSTIFY_VCENTER;
        for (var i = 0; i < 3; i++) {
            var y = Ui.pct(h, 0.29 + 0.12 * i);
            var lf = Graphics.FONT_XTINY;
            var vf = valueFont(w);
            var lw = dc.getTextWidthInPixels(_statLabel[i], lf);
            var val = _stat[i];
            if (lw + gap + dc.getTextWidthInPixels(val, vf) > maxW) {
                vf = Graphics.FONT_XTINY;   // never cut: both already XTINY at worst
                // Last step (218 px, FR / IT "no data"): gap down to 1%, then a dash.
                if (lw + Ui.pct(w, 0.01) + dc.getTextWidthInPixels(val, vf) > maxW) {
                    val = "--";
                }
            }
            dc.setColor(Ui.TEXT_2, Graphics.COLOR_TRANSPARENT);
            dc.drawText(xl, y, lf, _statLabel[i], Graphics.TEXT_JUSTIFY_LEFT | vc);
            dc.setColor(_statCol[i], Graphics.COLOR_TRANSPARENT);
            dc.drawText(xr, y, vf, val, Graphics.TEXT_JUSTIFY_RIGHT | vc);
        }
        var cx = w / 2;
        Ui.drawFit(dc, cx, Ui.pct(h, 0.65), _statLabel[3], Graphics.FONT_XTINY, Ui.pct(w, 0.70), Ui.TEXT_2);
        Ui.drawFit(dc, cx, Ui.pct(h, 0.75), _stat[3], valueFont(w), Ui.pct(w, 0.74), _statCol[3]);
    }
}

// Navigation (spec 08): DOWN / swipe up = next page (or previous day in the selection);
// UP / swipe down = previous page (or next day); START walks (see startKey); BACK /
// swipe right leaves the selection, else the screen. MENU and hold are consumed.
class AchievementsDelegate extends WatchUi.BehaviorDelegate {

    private var _view as AchievementsView;

    function initialize(view as AchievementsView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onBack() as Boolean {
        if (_view.selection() >= 0) {
            _view.select(-1);
        } else {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    function onNextPage() as Boolean {
        if (_view.selection() >= 0) {
            _view.moveSel(-1);
        } else {
            _view.nextPage();
        }
        return true;
    }

    function onPreviousPage() as Boolean {
        if (_view.selection() >= 0) {
            _view.moveSel(1);
        } else {
            _view.prevPage();
        }
        return true;
    }

    // START on button-only watches. On touch screens a tap may also arrive here: onTap handles it.
    function onSelect() as Boolean {
        if (System.getDeviceSettings().isTouchScreen) {
            return false;
        }
        _view.startKey();
        return true;
    }

    // START on touch watches: the key event (onSelect is left to taps).
    function onKey(evt as WatchUi.KeyEvent) as Boolean {
        if (evt.getKey() == WatchUi.KEY_ENTER && System.getDeviceSettings().isTouchScreen) {
            _view.startKey();
            return true;
        }
        return false;
    }

    // Page 2: a tap on a column selects it (again: unselects); outside the chart it leaves
    // the selection or goes to the next page. Other pages: next page.
    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        if (_view.page() != 2) {
            _view.nextPage();
            return true;
        }
        var xy = evt.getCoordinates();
        var ds = System.getDeviceSettings();
        var col = _view.barAt(xy[0], xy[1], ds.screenWidth, ds.screenHeight);
        if (col >= 0) {
            _view.select(col == _view.selection() ? -1 : col);
        } else if (_view.selection() >= 0) {
            _view.select(-1);
        } else {
            _view.nextPage();
        }
        return true;
    }

    function onHold(evt as WatchUi.ClickEvent) as Boolean {
        return true;
    }

    function onMenu() as Boolean {
        return true;
    }
}
