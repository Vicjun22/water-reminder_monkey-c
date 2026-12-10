import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

enum PickMode {
    PICK_WEIGHT,    // spec 04: kg / lb, shows the resulting goal
    PICK_GOAL,      // spec 05: ml / oz
    PICK_AMOUNT,    // spec 02: Custom amount, adds water
    PICK_BOTTLE,    // spec 06: favorite bottle
    PICK_START,     // spec 09: reminders start time (minutes since 0:00)
    PICK_END,       // spec 09: reminders end time
    PICK_QUICK      // spec 13: one quick amount (edit or add)
}

// Reusable value picker: goals, custom amount, bottle, reminder times and quick amounts.
// The value moves on the grid of the display unit (spec 11); confirm converts it
// back to the stored unit (ml, tenths of kg).
class GoalPickerView extends WatchUi.View {

    static function open(mode as PickMode) as Void {
        var view = new GoalPickerView(mode);
        WatchUi.pushView(view, new GoalPickerDelegate(view), WatchUi.SLIDE_LEFT);
    }

    // Quick amount (spec 13): oldMl = value being changed, -1 = add; startMl = first value.
    static function openQuick(oldMl as Number, startMl as Number) as Void {
        var view = new GoalPickerView(PICK_QUICK);
        view.setQuick(oldMl, startMl);
        WatchUi.pushView(view, new GoalPickerDelegate(view), WatchUi.SLIDE_LEFT);
    }

    private var _mode as PickMode;
    private var _value as Number = 0;
    private var _initial as Number = 0;     // value shown on open (audit B2)

    // Hold-to-repeat: a Timer that exists only while a key / finger is held.
    private var _rep as Timer.Timer? = null;
    private var _repDir as Number = 0;
    private var _repCount as Number = 0;
    private var _repEnd as Number = -100000;
    private var _min as Number = 0;
    private var _max as Number = 0;
    private var _step as Number = 1;
    private var _title as String;
    private var _unit as String = "";
    private var _resultFmt as String? = null;
    private var _is24 as Boolean = true;
    private var _am as String = "";
    private var _pm as String = "";
    private var _quickOld as Number = -1;
    private var _used as Array<Number>? = null;    // quick amounts already in the list (display unit)

    function initialize(mode as PickMode) {
        View.initialize();
        _mode = mode;
        var imp = Units.imp;
        _unit = Units.volUnit();
        if (mode == PICK_WEIGHT) {
            _unit = Units.weightUnit();
            if (imp) {
                grid(67, 440, 1, WaterLogic.dkgToLb(Store.weight));
            } else {
                grid(30, 200, 1, WaterLogic.dkgToKg(Store.weight));
            }
            _title = WatchUi.loadResource(Rez.Strings.WeightTitle) as String;
            _resultFmt = WatchUi.loadResource(Rez.Strings.WeightGoalResult) as String;
        } else if (mode == PICK_GOAL) {
            if (imp) {
                gridOz(36, 200, 4, Store.goal);
            } else {
                grid(WaterLogic.GOAL_MIN, WaterLogic.GOAL_MAX, 100, Store.goal);
            }
            _title = WatchUi.loadResource(Rez.Strings.ManualGoalTitle) as String;
        } else if (mode == PICK_AMOUNT) {
            if (imp) {
                grid(2, 34, 2, 8);
            } else {
                grid(50, 1000, 50, 250);
            }
            _title = WatchUi.loadResource(Rez.Strings.AddCustomTitle) as String;
        } else if (mode == PICK_QUICK) {
            _title = WatchUi.loadResource(Rez.Strings.AddCustomTitle) as String;    // grid in setQuick
        } else if (mode == PICK_BOTTLE) {
            if (imp) {
                gridOz(4, 50, 2, Store.bottle);
            } else {
                grid(Reminder.BOTTLE_MIN, Reminder.BOTTLE_MAX, 50, Store.bottle);
                _value = WaterLogic.snap(_value, _min, _max, _step);
            }
            _title = WatchUi.loadResource(Rez.Strings.BottleTitle) as String;
        } else {
            // Window always inside one day: start <= end - 30 min.
            _unit = "";
            if (mode == PICK_START) {
                grid(0, Store.effEnd() - Reminder.TIME_STEP, Reminder.TIME_STEP, Store.effStart());
                _title = WatchUi.loadResource(Rez.Strings.NotifStart) as String;
            } else {
                grid(Store.effStart() + Reminder.TIME_STEP, Reminder.TIME_LAST, Reminder.TIME_STEP, Store.effEnd());
                _title = WatchUi.loadResource(Rez.Strings.NotifEnd) as String;
            }
            _is24 = System.getDeviceSettings().is24Hour;
            if (!_is24) {
                _am = WatchUi.loadResource(Rez.Strings.TimeAm) as String;
                _pm = WatchUi.loadResource(Rez.Strings.TimePm) as String;
            }
        }
        _initial = _value;
    }

    // Quick amount grid: ml 50-1500 step 50, oz 2-50 step 2; a value off the grid starts
    // at the nearest one.
    function setQuick(oldMl as Number, startMl as Number) as Void {
        _quickOld = oldMl;
        if (Units.imp) {
            gridOz(Reminder.QUICK_OZ_MIN, Reminder.QUICK_OZ_MAX, Reminder.QUICK_OZ_STEP, startMl);
        } else {
            grid(Reminder.QUICK_MIN, Reminder.QUICK_MAX, Reminder.QUICK_STEP, startMl);
            _value = WaterLogic.snap(_value, _min, _max, _step);
        }
        _initial = _value;
        // The other values of the list, as shown: the picker skips them (no repeats,
        // also when two ml values show as the same oz).
        var list = Store.quick();
        var used = [] as Array<Number>;
        var old = (oldMl >= 0) ? Units.volNum(oldMl) : -1;
        for (var i = 0; i < list.size(); i++) {
            var n = Units.volNum(list[i]);
            if (n != old) {
                used.add(n);
            }
        }
        _used = used;
    }

    // Range and start value (clamped; a metric value off the step grid is kept as is).
    private function grid(lo as Number, hi as Number, step as Number, v as Number) as Void {
        _min = lo;
        _max = hi;
        _step = step;
        _value = WaterLogic.clamp(v, lo, hi);
    }

    // oz grid starting at the valid value nearest to a stored ml value (500 ml -> 16 oz).
    private function gridOz(lo as Number, hi as Number, step as Number, ml as Number) as Void {
        var k = ((ml / Reminder.ML_PER_OZ - lo) / step + 0.5).toNumber();
        grid(lo, hi, step, lo + (k < 0 ? 0 : k) * step);
    }

    // Starts repeating `dir` while held: first step after 0.5 s (now if `now`),
    // then faster (250 ms down to 60 ms). Stops at the limit.
    function startRepeat(dir as Number, now as Boolean) as Void {
        stopRepeat();
        _repDir = dir;
        _repCount = 0;
        _repEnd = -100000;
        if (now) {
            repeatStep();
        }
        var t = new Timer.Timer();
        _rep = t;
        t.start(method(:repeatStep), now ? 400 : 500, false);
    }

    function repeatStep() as Void {
        var before = _value;
        adjust(_repDir);
        _repCount++;
        var t = _rep;
        if (t == null) {
            return;     // immediate first step: the timer is started by startRepeat
        }
        if (_value == before) {
            stopRepeat();   // limit reached
            return;
        }
        var ms = 250 - _repCount * 20;
        t.start(method(:repeatStep), ms < 60 ? 60 : ms, false);
    }

    function stopRepeat() as Void {
        var t = _rep;
        if (t != null) {
            t.stop();
            _rep = null;
        }
        if (_repCount > 0) {
            _repEnd = System.getTimer();
        }
    }

    // A hold repeated during the current press or just ended: the press's single
    // step (behavior / tap at release) is not applied again.
    function repeatedRecently() as Boolean {
        return (_rep != null && _repCount > 0) || System.getTimer() - _repEnd < 500;
    }

    function onHide() as Void {
        stopRepeat();
    }

    // +1 / -1 step; stops at the limits (no wrap). Redraws only on change.
    function adjust(dir as Number) as Void {
        var v = WaterLogic.clamp(_value + dir * _step, _min, _max);
        var used = _used;
        if (used != null) {
            // Quick amount: jump over the values already in the list; none free -> stay.
            while (used.indexOf(v) >= 0) {
                var n = v + dir * _step;
                if (n < _min || n > _max) {
                    v = _value;
                    break;
                }
                v = n;
            }
        }
        if (v != _value) {
            _value = v;
            WatchUi.requestUpdate();
        }
    }

    // Stored value to save on confirm, or null when nothing must change.
    // Confirming without moving the value never rewrites it through a unit
    // conversion (2500 ml -> 84 oz -> 2484 ml; audit B2).
    function storedValue() as Number? {
        var same = (_value == _initial);
        if (_mode == PICK_WEIGHT) {
            // Unchanged saved weight is kept as is; its goal is still applied.
            return (same && Store.weightSaved) ? Store.weight : Units.toDkg(_value);
        }
        if (_mode == PICK_AMOUNT) {
            return Units.toMl(_value);      // an addition, always
        }
        if (_mode == PICK_QUICK) {
            // Changing without moving writes nothing; adding always adds.
            return (same && _quickOld >= 0) ? null : Units.toMl(_value);
        }
        if (same) {
            return null;
        }
        return (_mode == PICK_GOAL || _mode == PICK_BOTTLE) ? Units.toMl(_value) : _value;
    }

    function confirm() as Void {
        var v = storedValue();
        if (_mode == PICK_AMOUNT && v != null) {
            Feedback.addFromMenu(v);
            // Close the picker and the Add water menu: back to the main screen.
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        } else if (_mode == PICK_QUICK) {
            if (v != null) {
                Store.setQuick(_quickOld, v);
                QuickMenu.focusMl = v;
            }
            if (_quickOld >= 0) {
                // Change: straight back to Amounts (picker + action menu).
                WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            }
        } else if (v != null) {
            if (_mode == PICK_WEIGHT) {
                Store.setWeight(v);
                Store.setGoal(WaterLogic.goalFromWeight(v));
            } else if (_mode == PICK_GOAL) {
                Store.setGoal(v);
            } else if (_mode == PICK_BOTTLE) {
                Store.setBottle(v);
            } else if (_mode == PICK_START) {
                Store.setNotifStart(v);
            } else {
                Store.setNotifEnd(v);
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;

        dc.setColor(Ui.BG, Ui.BG);
        dc.clear();
        Ui.antiAlias(dc);

        var small = Ui.titleFont(dc);
        Ui.drawFit(dc, cx, Ui.pct(h, 0.17), _title, small, Ui.pct(w, 0.59), Ui.TEXT_2);

        var aw = Ui.pct(w, 0.08);
        var ah = Ui.pct(h, 0.04);
        Ui.drawTriangle(dc, cx, Ui.pct(h, 0.27), aw, ah, true, _value < _max ? Ui.WATER : Ui.TRACK);
        Ui.drawTriangle(dc, cx, Ui.pct(h, 0.68), aw, ah, false, _value > _min ? Ui.WATER : Ui.TRACK);

        drawValue(dc, cx, Ui.pct(h, 0.47), Ui.pct(w, 0.80));

        var res = resultText();
        if (res != null) {
            Ui.drawFit(dc, cx, Ui.pct(h, 0.81), res, small, Ui.pct(w, 0.66), Ui.WATER);
        }

        Ui.drawCheck(dc, Ui.pct(w, 0.87), Ui.pct(h, 0.29), Ui.pct(w, 0.05), Ui.TEXT);
    }

    // Text on the 81% line (resulting goal of the weight picker), or null.
    private function resultText() as String? {
        var fmt = _resultFmt;
        if (fmt == null) {
            return null;
        }
        return Lang.format(fmt, [Units.vol(WaterLogic.goalFromWeight(Units.toDkg(_value)))]);
    }

    // Number text and unit for the current value.
    private function valueParts() as [String, String] {
        if (_mode != PICK_START && _mode != PICK_END) {
            return [_value.toString(), _unit];
        }
        var hr = _value / 60;
        var mn = _value % 60;
        var unit = "";
        if (!_is24) {
            unit = (hr < 12) ? _am : _pm;
            hr = hr % 12;
            if (hr == 0) {
                hr = 12;
            }
        }
        return [hr.toString() + ":" + mn.format("%02d"), unit];
    }

    // "number unit" group centered on cx; unit aligned to the number baseline.
    private function drawValue(dc as Graphics.Dc, cx as Number, cy as Number, maxW as Number) as Void {
        var parts = valueParts();
        var num = parts[0];
        var unit = parts[1];
        var unitFont = Graphics.FONT_SMALL;
        var numFont = Graphics.FONT_NUMBER_HOT;
        var gap = (unit.length() > 0) ? dc.getTextWidthInPixels(" ", unitFont) : 0;
        var unitW = dc.getTextWidthInPixels(unit, unitFont);
        var numW = dc.getTextWidthInPixels(num, numFont);
        // Too wide, or too tall for the arrows (27% / 68%) on small screens (218 px):
        // one step down (spec 04, 1.1.0).
        if (numW + gap + unitW > maxW
                || Ui.ink(numFont) / 2 > dc.getHeight() * 18 / 100) {
            numFont = Graphics.FONT_NUMBER_MEDIUM;
            numW = dc.getTextWidthInPixels(num, numFont);
        }
        var x = cx - (numW + gap + unitW) / 2;
        var numTop = cy - dc.getFontHeight(numFont) / 2;
        var baseline = numTop + Graphics.getFontAscent(numFont);
        dc.setColor(Ui.TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, numTop, numFont, num, Graphics.TEXT_JUSTIFY_LEFT);
        if (unitW > 0) {
            dc.setColor(Ui.TEXT_2, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x + numW + gap, baseline - Graphics.getFontAscent(unitFont), unitFont, unit,
                Graphics.TEXT_JUSTIFY_LEFT);
        }
    }
}
