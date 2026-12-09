import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

// Glance (spec 10): title, "1,2 / 2,5 L" (or "41 / 85 oz"), a progress bar with the
// pace marker and, while the goal is open and reminders are on, a status line:
// "On pace" (pace mode, not behind) or "Next: 14:00".
// Reads Storage only through Reminder, once per clock minute (audit P2-4); no
// background is painted (system theme). Redrawn only when the system calls onUpdate.
(:glance)
class WaterGlanceView extends WatchUi.GlanceView {

    private const TRACK = 0x555555;
    private const TEXT = 0xFFFFFF;
    private const TEXT_2 = 0xAAAAAA;
    private const WATER = 0x00AAFF;
    private const SUCCESS = 0x00FF55;

    private var _imp as Boolean = false;
    private var _unit as String = "";
    private var _sep as String = "";
    private var _title as String;
    private var _titleFont as Graphics.FontDefinition? = null;

    // Snapshot of the data, rebuilt when the clock minute changes.
    private var _snap as Number = -1;
    private var _total as Number = 0;
    private var _goal as Number = 1;
    private var _text as String = "";
    private var _font as Graphics.FontDefinition = Graphics.FONT_MEDIUM;
    private var _pace as Number = -1;       // pace target (ml), -1 = no marker
    private var _status as String? = null;  // status line, null = none
    private var _statusShort as String = "";  // fallback: the time alone

    function initialize() {
        GlanceView.initialize();
        _title = Application.loadResource(Rez.Strings.AppName) as String;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var now = Time.now().value();
        if (now / 60 != _snap) {
            _snap = now / 60;
            snapshot(dc, w, now);
        }
        var vc = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

        var titleFont = _titleFont;
        if (titleFont == null) {
            titleFont = fitTitle(dc, w, h);
        }
        dc.setColor(TEXT_2, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, h * 20 / 100, titleFont, _title, vc);

        dc.setColor(TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, h * 52 / 100, _font, _text, vc);

        // Bottom row (y = 85%): bar or dash, then the status line after it.
        var bh = h * 10 / 100;
        if (bh < 4) {
            bh = 4;
        }
        var cy = h * 85 / 100;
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
        var status = _status;
        var barW = w;
        if (status != null) {
            if (total <= 0) {
                barW = 0;               // nothing yet: dash only, no grey "dead" bar
            } else {
                var tw = dc.getTextWidthInPixels(status, Graphics.FONT_XTINY);
                if (tw > w * 55 / 100) {
                    status = _statusShort;
                    tw = dc.getTextWidthInPixels(status, Graphics.FONT_XTINY);
                }
                barW = w - tw - gap;
            }
        }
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
        // Pace marker on the bar (inside the reminder window only).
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
        if (status != null) {
            var x0 = (barW > 0 ? barW : dash) + gap;
            if (dc.getTextWidthInPixels(status, Graphics.FONT_XTINY) > w - x0) {
                status = _statusShort;      // never cut: the time alone
            }
            dc.setColor(TEXT_2, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x0, cy, Graphics.FONT_XTINY, status, vc);
        }
    }

    // Reads everything once per minute: total, goal, unit, value text, pace and status.
    private function snapshot(dc as Graphics.Dc, w as Number, now as Number) as Void {
        var today = Reminder.dayOf(Time.now());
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
        // Widest font that fits the glance width: MEDIUM -> SMALL -> TINY.
        _font = Graphics.FONT_MEDIUM;
        if (dc.getTextWidthInPixels(_text, _font) > w) {
            _font = Graphics.FONT_SMALL;
            if (dc.getTextWidthInPixels(_text, _font) > w) {
                _font = Graphics.FONT_TINY;
            }
        }
        var ct = System.getClockTime();
        var nowMin = ct.hour * 60 + ct.min;
        var sch = Reminder.schedule();
        _pace = Reminder.paceAt(_goal, nowMin, sch);
        _status = null;
        if (_total >= _goal || !Reminder.readBool(Reminder.K_NOTIF_ON, true)) {
            return;
        }
        var pace = Reminder.readBool(Reminder.K_PACE, true);
        if (pace && _pace >= 0 && !Reminder.isBehind(_total, _goal, nowMin, sch[0], sch[1], sch[2])) {
            _status = Application.loadResource(Rez.Strings.GlancePace) as String;
            _statusShort = _status as String;
            return;
        }
        // A registration time in the future (clock moved back) is ignored (audit M3).
        var reg = Reminder.readNum(Reminder.K_REG_AT, 0, Reminder.DAY_MAX, -1);
        if (reg > now) {
            reg = -1;
        }
        var m = Reminder.nextRemind(now, Time.today().value(), sch[0], sch[1], sch[2], reg,
            Reminder.readNum(Reminder.K_LAST_REMIND, 0, Reminder.DAY_MAX, -1),
            Reminder.readNum(Reminder.K_LAST_LOG, 0, Reminder.DAY_MAX, -1), pace);
        var is24 = System.getDeviceSettings().is24Hour;
        _statusShort = GlanceFmt.clock(m, is24,
            is24 ? "" : Application.loadResource(m < 720 ? Rez.Strings.TimeAm : Rez.Strings.TimePm) as String);
        _status = Lang.format(Application.loadResource(Rez.Strings.GlanceNext) as String, [_statusShort]);
    }

    // Title font and length, once: the system glance font if it fits, else XTINY; as a
    // last resort the name is shortened. The width is the useful chord of the round
    // screen at the title's height (tester B2), assuming the glance band is vertically
    // centered and its right edge at most at the screen's right edge.
    private function fitTitle(dc as Graphics.Dc, w as Number, h as Number) as Graphics.FontDefinition {
        var ds = System.getDeviceSettings();
        var sw = ds.screenWidth;
        var r = (sw < ds.screenHeight ? sw : ds.screenHeight) * 0.96 / 2;
        var dy = ds.screenHeight / 2 - ((ds.screenHeight - h) / 2 + h * 20 / 100);
        var avail = w;
        if (dy < r) {
            var right = (sw / 2 + Math.sqrt(r * r - dy * dy)).toNumber();
            var a2 = right - (sw - w);
            if (a2 < avail) {
                avail = a2;
            }
        }
        var f = Graphics.FONT_XTINY;
        if (Graphics has :FONT_GLANCE && dc.getTextWidthInPixels(_title, Graphics.FONT_GLANCE) <= avail) {
            f = Graphics.FONT_GLANCE;
        }
        while (_title.length() > 1 && dc.getTextWidthInPixels(_title, f) > avail) {
            _title = _title.substring(0, _title.length() - 1) as String;
        }
        _titleFont = f;
        return f;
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
