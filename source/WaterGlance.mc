import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Glance (spec 10, 1.1.0): title (never cut: full name, short name or none), "1,2 / 2,5 L"
// (or "41 / 85 oz"), a progress bar with the pace marker and, while the goal is open
// and reminders are on, a status line: "Paused today", "Next: mon 8:00" (next reminder
// on another day), "On pace" (pace mode, not behind) or "Next: 14:00".
// Reads Storage only through Reminder, once per clock minute (audit P2-4); no
// background is painted (system theme). Redrawn only when the system calls onUpdate.
(:glance)
class WaterGlanceView extends WatchUi.GlanceView {

    private const TRACK = 0x555555;
    private const TEXT = 0xFFFFFF;
    private const TEXT_2 = 0xAAAAAA;
    private const WATER = 0x00AAFF;
    private const SUCCESS = 0x00FF55;
    private const TITLE_Y = 18;     // title center, % of the glance height (both layouts use it)
    // Round screens (tester B2). The glance slot is not always centered on the screen
    // (the simulator draws it at the top), so the chord cannot be computed at run time.
    // Status line and pause symbol: SAFE_PCT of the width, same margin on both sides.
    // Title (18% of the height, where the circle is narrowest when the slot is at the
    // top): from TITLE_L to TITLE_R % of the width, measured on the simulator geometry of
    // 18 devices (worst: right edge 66% on fr255s / fr265s / fr165 / venu3s, left 8% on
    // fenix 9 Pro 51 mm).
    private const SAFE_PCT = 85;
    private const TITLE_L = 8;
    private const TITLE_R = 66;

    private var _imp as Boolean = false;
    private var _unit as String = "";
    private var _sep as String = "";
    private var _title as String? = null;   // null = no title (2-line layout)
    private var _titleFont as Graphics.FontDefinition = Graphics.FONT_XTINY;
    private var _titleDone as Boolean = false;
    private var _x0 as Number = 0;          // left margin of the safe width
    private var _safeW as Number = 0;       // safe width for the status / pause symbol
    private var _tx as Number = 0;          // title box: left x and width
    private var _tw as Number = 0;

    // Snapshot of the data, rebuilt when the clock minute changes.
    private var _snap as Number = -1;
    private var _total as Number = 0;
    private var _goal as Number = 1;
    private var _text as String = "";
    private var _font as Graphics.FontDefinition = Graphics.FONT_MEDIUM;
    private var _showTitle as Boolean = true;
    private var _pace as Number = -1;       // pace target (ml), -1 = no marker
    private var _status as String? = null;  // status line, null = none
    private var _statusShort as String? = null;  // fallback, null = none
    private var _paused as Boolean = false; // paused today: pause symbol when no text fits

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        if (!_titleDone) {
            safeArea(w);
            fitTitle(dc);
        }
        var now = Time.now().value();
        if (now / 60 != _snap) {
            _snap = now / 60;
            snapshot(dc, w, h, now);
        }
        var vc = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        var title = _title;
        var withTitle = _showTitle && title != null;
        if (withTitle) {
            dc.setColor(TEXT_2, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_tx, h * TITLE_Y / 100, _titleFont, title as String, vc);
        }
        dc.setColor(TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, h * (withTitle ? 50 : 34) / 100, _font, _text, vc);

        // Bottom row: bar or dash, then the status line after it.
        var bh = barH(h);
        var cy = h * (withTitle ? 84 : 74) / 100;
        var by = cy - bh / 2;
        var rad = bh / 2;
        var total = _total;
        var goal = _goal;
        if (total >= goal) {
            dc.setColor(SUCCESS, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(0, by, w, bh, rad);
            return;
        }
        var dash = w * 8 / 100;
        if (dash < 2 * bh) {
            dash = 2 * bh;
        }
        var gap = w * 4 / 100;
        // Status text that fits whole (never cut): full, short, or none.
        var right = _x0 + _safeW;      // nothing of the status line goes past this
        var limit = (total <= 0) ? right - dash - gap : w * 55 / 100;
        if (limit > right - gap - bh) {
            limit = right - gap - bh;   // the bar keeps at least a dot
        }
        var status = _status;
        if (status != null && dc.getTextWidthInPixels(status, Graphics.FONT_XTINY) > limit) {
            status = _statusShort;
            if (status != null && dc.getTextWidthInPixels(status, Graphics.FONT_XTINY) > limit) {
                status = null;
            }
        }
        // Pause symbol when "Paused today" does not fit: two bars, gap = bar width.
        var pw2 = w * 15 / 1000;
        if (pw2 < 2) {
            pw2 = 2;
        }
        var icon = (status == null && _paused);
        var tail = 0;
        if (status != null) {
            tail = dc.getTextWidthInPixels(status, Graphics.FONT_XTINY) + gap;
        } else if (icon) {
            tail = 3 * pw2 + gap;
        }
        var barW = (total <= 0 && tail > 0) ? 0 : (tail > 0 ? right - tail : w);    // nothing yet: dash only
        if (barW > 0) {
            dc.setColor(TRACK, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(0, by, barW, bh, rad);
        }
        var pw = (total <= 0) ? dash : barW * total / goal;
        if (pw < bh) {
            pw = bh;    // a sliver still reads as a rounded dot
        }
        dc.setColor(WATER, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(0, by, pw, bh, rad);
        // Pace marker on the bar (inside the reminder window only; also when paused).
        if (barW > 0 && _pace >= 0) {
            var mw = w / 100;
            if (mw < 2) {
                mw = 2;
            }
            var ext = bh / 4;
            if (ext < 2) {
                ext = 2;
            }
            var x = barW * _pace / goal;
            if (x < mw / 2) {
                x = mw / 2;
            } else if (x > barW - mw / 2) {
                x = barW - mw / 2;
            }
            dc.setColor(TEXT, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x - mw / 2, by - ext, mw, bh + 2 * ext);
        }
        var x0 = (barW > 0 ? barW : dash) + gap;
        dc.setColor(TEXT_2, Graphics.COLOR_TRANSPARENT);
        if (status != null) {
            dc.drawText(x0, cy, Graphics.FONT_XTINY, status, vc);
        } else if (icon) {
            var ih = bh * 3 / 2;
            dc.fillRectangle(x0, cy - ih / 2, pw2, ih);
            dc.fillRectangle(x0 + 2 * pw2, cy - ih / 2, pw2, ih);
        }
    }

    // Bar height: 10% of the glance, at least 4 px.
    private function barH(h as Number) as Number {
        var bh = h * 10 / 100;
        return bh < 4 ? 4 : bh;
    }

    // Reads everything once per minute: total, goal, unit, value text and font, pace, status.
    private function snapshot(dc as Graphics.Dc, w as Number, h as Number, now as Number) as Void {
        var today = Reminder.dayOf(new Time.Moment(now));
        _total = Reminder.todayTotal(today);
        _goal = Reminder.goalToday(today);
        if (_goal <= 0) {
            _goal = 1;
        }
        var imp = Reminder.imperial();
        if (imp != _imp || _unit.length() == 0) {
            _imp = imp;
            if (imp) {
                _unit = Reminder.volUnit(true);
            } else {
                _unit = Application.loadResource(Rez.Strings.UnitL) as String;
                _sep = Application.loadResource(Rez.Strings.DecimalSep) as String;
            }
        }
        _text = (_imp ? GlanceFmt.oz(_total, _goal) : GlanceFmt.liters(_total, _goal, _sep)) + " " + _unit;
        // Value font: the largest of MEDIUM -> SMALL -> TINY that fits the width and the
        // height left (title + value + bottom row + 2 x 2 px <= h). If not even TINY fits
        // with the title, the title goes: the value matters more in the carousel.
        var row = dc.getFontHeight(Graphics.FONT_XTINY);
        var bh = barH(h);
        if (bh > row) {
            row = bh;
        }
        var hTit = (_title != null) ? dc.getFontHeight(_titleFont) : 0;
        _showTitle = (_title != null);
        var f = valueFont(dc, w, h - hTit - row - 4);
        if (f == null && _showTitle) {
            _showTitle = false;
            f = valueFont(dc, w, h - row - 4);
        }
        _font = (f != null) ? f : Graphics.FONT_TINY;

        var ct = System.getClockTime();
        var nowMin = ct.hour * 60 + ct.min;
        var sch = Reminder.schedule();
        _pace = Reminder.paceAt(_goal, nowMin, sch);
        _status = null;
        _statusShort = null;
        _paused = false;
        if (_total >= _goal || !Reminder.readBool(Reminder.K_NOTIF_ON, true)) {
            return;
        }
        var paused = Reminder.pauseDay();
        if (paused == today) {
            _paused = true;
            _status = Application.loadResource(Rez.Strings.GlancePaused) as String;
            return;
        }
        // A registration time in the future (clock moved back) is ignored (audit M3).
        var reg = Reminder.readNum(Reminder.K_REG_AT, 0, Reminder.DAY_MAX, -1);
        if (reg > now) {
            reg = -1;
        }
        var pace = Reminder.readBool(Reminder.K_PACE, true);
        var next = Reminder.nextRemind(now, Time.today().value(), today, sch, reg,
            Reminder.readNum(Reminder.K_LAST_REMIND, 0, Reminder.DAY_MAX, -1),
            Reminder.readNum(Reminder.K_LAST_LOG, 0, Reminder.DAY_MAX, -1), pace,
            Reminder.daysMask(), paused);
        if (next < 0) {
            return;
        }
        var m = new Time.Moment(next);
        var info = Gregorian.info(m, Time.FORMAT_MEDIUM);
        var min = info.hour * 60 + info.min;
        var is24 = System.getDeviceSettings().is24Hour;
        var clock = GlanceFmt.clock(min, is24,
            is24 ? "" : Application.loadResource(min < 720 ? Rez.Strings.TimeAm : Rez.Strings.TimePm) as String);
        var fmt = Application.loadResource(Rez.Strings.GlanceNext) as String;
        if (Reminder.dayOf(m) != today) {
            // Another day: always with the day (system abbreviation, watch language);
            // never the time alone (spec 10, 1.1.0).
            var when = (info.day_of_week as String) + " " + clock;
            _status = Lang.format(fmt, [when]);
            _statusShort = when;
            return;
        }
        if (pace && _pace >= 0 && !Reminder.isBehind(_total, _goal, nowMin, sch[0], sch[1], sch[2])) {
            _status = Application.loadResource(Rez.Strings.GlancePace) as String;
            return;
        }
        _status = Lang.format(fmt, [clock]);
        _statusShort = clock;
    }

    // Largest value font that fits the width and maxH; null = none.
    private function valueFont(dc as Graphics.Dc, w as Number, maxH as Number) as Graphics.FontDefinition? {
        var fonts = [Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY] as Array<Graphics.FontDefinition>;
        for (var i = 0; i < fonts.size(); i++) {
            if (dc.getTextWidthInPixels(_text, fonts[i]) <= w && dc.getFontHeight(fonts[i]) <= maxH) {
                return fonts[i];
            }
        }
        return null;
    }

    // Safe boxes on round screens (see SAFE_PCT, TITLE_L, TITLE_R); whole width otherwise.
    private function safeArea(w as Number) as Void {
        _safeW = w;
        _x0 = 0;
        _tx = 0;
        _tw = w;
        if (System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_ROUND) {
            _safeW = w * SAFE_PCT / 100;
            _x0 = (w - _safeW) / 2;
            _tx = w * TITLE_L / 100;
            _tw = w * TITLE_R / 100 - _tx;
        }
    }

    // Title, once (only changes with the language): AppName in the glance font, AppName in
    // XTINY, AppNameShort in the glance font, then in XTINY; none fits whole -> no title.
    private function fitTitle(dc as Graphics.Dc) as Void {
        _titleDone = true;
        var avail = _tw;
        var names = [Rez.Strings.AppName, Rez.Strings.AppNameShort] as Array<ResourceId>;
        for (var i = 0; i < 2; i++) {
            var t = Application.loadResource(names[i]) as String;
            if (Graphics has :FONT_GLANCE && dc.getTextWidthInPixels(t, Graphics.FONT_GLANCE) <= avail) {
                _title = t;
                _titleFont = Graphics.FONT_GLANCE;
                return;
            }
            if (dc.getTextWidthInPixels(t, Graphics.FONT_XTINY) <= avail) {
                _title = t;
                _titleFont = Graphics.FONT_XTINY;
                return;
            }
        }
        _title = null;
    }
}

// Value text for the glance (pure, tested). No locale formatting: separator from resources.
(:glance)
module GlanceFmt {

    // Liters with 1 decimal: total rounded down (never shows the goal met too early),
    // goal to the nearest 0.1 L; total >= goal shows at least the goal.
    function liters(total as Number, goal as Number, sep as String) as String {
        var t = total / 100;
        var g = (goal + 50) / 100;
        if (total >= goal && t < g) {
            t = g;
        }
        return dl(t, sep) + " / " + dl(g, sep);
    }

    // Time of day: "14:00" (24 h) or "2:00 PM" (suffix = TimeAm / TimePm).
    function clock(m as Number, is24 as Boolean, suffix as String) as String {
        var hr = m / 60;
        var mn = (m % 60).format("%02d");
        if (is24) {
            return hr.toString() + ":" + mn;
        }
        hr = hr % 12;
        return (hr == 0 ? 12 : hr).toString() + ":" + mn + " " + suffix;
    }

    // Deciliters as "1,2".
    function dl(v as Number, sep as String) as String {
        return (v / 10).toString() + sep + (v % 10).toString();
    }

    // Whole oz with the same rule: total rounded down, goal to the nearest.
    function oz(total as Number, goal as Number) as String {
        var t = (total / Reminder.ML_PER_OZ).toNumber();
        var g = Reminder.mlToOz(goal);
        if (total >= goal && t < g) {
            t = g;
        }
        return t.toString() + " / " + g.toString();
    }
}
