import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

// Glance (spec 10): title, "1,2 / 2,5 L" (or "41 / 85 oz") and a progress bar.
// Reads Storage only through Reminder; no background is painted (system theme).
// Redrawn only when the system calls onUpdate: no timer.
(:glance)
class WaterGlanceView extends WatchUi.GlanceView {

    private const TRACK = 0x555555;
    private const TEXT = 0xFFFFFF;
    private const TEXT_2 = 0xAAAAAA;
    private const WATER = 0x00AAFF;
    private const SUCCESS = 0x00FF55;

    // Cached: strings and unit once; title / its font measured once; value text only
    // rebuilt when total or goal change (onUpdate runs often with liveUpdates).
    private var _imp as Boolean = false;
    private var _unit as String = "";
    private var _sep as String = "";
    private var _title as String;
    private var _titleFont as Graphics.FontDefinition? = null;
    private var _text as String = "";
    private var _font as Graphics.FontDefinition = Graphics.FONT_MEDIUM;
    private var _lastTotal as Number = -1;
    private var _lastGoal as Number = -1;

    function initialize() {
        GlanceView.initialize();
        _title = Application.loadResource(Rez.Strings.AppName) as String;
        loadUnit(Reminder.imperial());
    }

    // Unit strings for the effective unit (user choice or watch, spec 11).
    private function loadUnit(imp as Boolean) as Void {
        _imp = imp;
        if (imp) {
            _unit = Reminder.volUnit(true);
        } else {
            _unit = Application.loadResource(Rez.Strings.UnitL) as String;
            _sep = Application.loadResource(Rez.Strings.DecimalSep) as String;
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var today = Reminder.dayOf(Time.now());
        var total = Reminder.todayTotal(today);
        var goal = Reminder.goalToday(today);
        var vc = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

        // Title must fit the glance width (it was cut on some screens): the system
        // glance font if it fits, else XTINY; as a last resort the app name is shortened.
        var titleFont = _titleFont;
        if (titleFont == null) {
            titleFont = Graphics.FONT_XTINY;
            if (Graphics has :FONT_GLANCE && dc.getTextWidthInPixels(_title, Graphics.FONT_GLANCE) <= w) {
                titleFont = Graphics.FONT_GLANCE;
            }
            while (_title.length() > 1 && dc.getTextWidthInPixels(_title, titleFont) > w) {
                _title = _title.substring(0, _title.length() - 1) as String;
            }
            _titleFont = titleFont;
        }
        dc.setColor(TEXT_2, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, h * 20 / 100, titleFont, _title, vc);

        // The unit is part of the cache key: a change in Settings shows on the next draw.
        var imp = Reminder.imperial();
        if (imp != _imp) {
            loadUnit(imp);
            _lastTotal = -1;
        }
        if (total != _lastTotal || goal != _lastGoal) {
            _lastTotal = total;
            _lastGoal = goal;
            _text = (_imp ? GlanceFmt.oz(total, goal) : GlanceFmt.liters(total, goal, _sep)) + " " + _unit;
            // Widest font that fits the glance width: MEDIUM -> SMALL -> TINY.
            _font = Graphics.FONT_MEDIUM;
            if (dc.getTextWidthInPixels(_text, _font) > w) {
                _font = Graphics.FONT_SMALL;
                if (dc.getTextWidthInPixels(_text, _font) > w) {
                    _font = Graphics.FONT_TINY;
                }
            }
        }
        dc.setColor(TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, h * 52 / 100, _font, _text, vc);

        // Bar: track, then progress (min(total/goal, 1)); goal met -> whole bar SUCCESS.
        var bh = h * 10 / 100;
        if (bh < 4) {
            bh = 4;
        }
        var by = h * 85 / 100 - bh / 2;
        var rad = bh / 2;
        if (total >= goal) {
            dc.setColor(SUCCESS, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(0, by, w, bh, rad);
            return;
        }
        dc.setColor(TRACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(0, by, w, bh, rad);
        var pw = (goal > 0) ? (w * total) / goal : 0;
        if (pw > 0) {
            if (pw < bh) {
                pw = bh;    // a sliver still reads as a rounded dot
            }
            dc.setColor(WATER, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(0, by, pw, bh, rad);
        }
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

    // Deciliters as "1,2".
    function dl(v as Number, sep as String) as String {
        return (v / 10).toString() + sep + (v % 10).toString();
    }

    // Whole oz with the same rule: total rounded down, goal to the nearest.
    function oz(total as Number, goal as Number) as String {
        var t = (total / 29.5735).toNumber();
        var g = Reminder.mlToOz(goal);
        if (total >= goal && t < g) {
            t = g;
        }
        return t.toString() + " / " + g.toString();
    }
}
