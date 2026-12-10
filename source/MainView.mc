import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Hold-START state machine phases (spec 01).
enum HoldPhase {
    HOLD_IDLE,      // nothing pressed
    HOLD_PRESSED,   // < 0.5 s
    HOLD_PREVIEW,   // 0.5-1.5 s: "+N ml" in TRACK
    HOLD_DONE       // 1.5 s reached: shortcut fired
}

// Main screen (spec 01) and its celebrations (spec 07).
// One Timer, reused for the hold phases, the notices, the animations and,
// when nothing else runs, a one-shot until the next local midnight + 2 s.
class MainView extends WatchUi.View {

    private const HOLD_PREVIEW_MS = 500;
    private const HOLD_ADD_MS = 1000;   // after the 0.5 s preview -> 1.5 s total
    private const NOTICE_MS = 4000;     // "+N ml", undoable (counted again from the release)
    private const PRESS_WAIT_MS = 300;  // short release without onSelect: open anyway
    private const PRESS_ABSORB_MS = 1000; // late onSelect of a finished press is consumed
    private const UNDONE_MS = 1000;     // "-N ml"
    private const FRAME_MS = 200;
    private const FRAMES = 5;
    private const FRAME_STILL = 6;      // still phase after the 5 animated frames

    private var _timer as Timer.Timer;
    private var _visible as Boolean = false;
    private var _phase as HoldPhase = HOLD_IDLE;
    private var _press as Number = WaterLogic.PRESS_DONE;   // START short-press cycle
    private var _pressEnd as Number = -100000;
    private var _notice as String? = null;   // text on the 71% line while not null
    private var _noticeColor as Number = Ui.SUCCESS;
    private var _undoable as Boolean = false; // "+N ml" notice: tap (and BACK) undoes it
    private var _backUndo as Boolean = true;  // false for a notification button: BACK exits

    // Animation state (0 = none).
    private var _anim as Number = 0;
    private var _queue as Number = 0;
    private var _frame as Number = 0;
    private var _from as Number = 0;          // total before the addition (ring start)
    private var _afterAnim as Number = 0;     // ml for the undo notice after the animation
    private var _line1 as String = "";
    private var _line2 as String = "";

    // Ray directions (cos, sin) for 0, 45, ..., 315 degrees.
    private const RAYS = [
        [1.0, 0.0], [0.7071, 0.7071], [0.0, 1.0], [-0.7071, 0.7071],
        [-1.0, 0.0], [-0.7071, -0.7071], [0.0, -1.0], [0.7071, -0.7071]
    ];

    private var _track as Number = Ui.TRACK;
    private var _full as Number = Ui.SUCCESS;   // full ring outside the animation
    private var _amoled as Boolean = false;

    // Texts that depend on the data, rebuilt only when the data changes.
    private var _days as String = "";
    private var _goalText as String = "";
    private var _pctText as String = "";
    private var _tipText as String = "";

    private var _sStreakLabel as String;
    private var _sOfGoal as String;
    private var _sMore as String;
    private var _sUndo as String;
    private var _sUndoMenu as String;
    private var _sHold as String;

    function initialize() {
        View.initialize();
        _timer = new Timer.Timer();
        _sStreakLabel = WatchUi.loadResource(Rez.Strings.StreakLabel) as String;
        _sOfGoal = WatchUi.loadResource(Rez.Strings.MainOfGoal) as String;
        _sMore = WatchUi.loadResource(Rez.Strings.HintMore) as String;
        // Touch screens say "Tap to undo"; button-only watches "BACK to undo" (by capability).
        var touch = System.getDeviceSettings().isTouchScreen;
        _sUndo = WatchUi.loadResource(touch ? Rez.Strings.UndoHintTouch : Rez.Strings.UndoHint) as String;
        _sUndoMenu = WatchUi.loadResource(Rez.Strings.UndoHintMenu) as String;
        _sHold = WatchUi.loadResource(Rez.Strings.HintHold) as String;
        // Darker track only where the screen needs burn-in protection (AMOLED), by capability.
        _amoled = Ui.amoled();
        if (_amoled) {
            _track = Ui.TRACK_AMOLED;
            _full = Ui.SUCCESS_RING_AMOLED;
        }
    }

    // Rebuilds the data-dependent texts (on show, after an addition, after an animation).
    private function refreshTexts() as Void {
        var n = Store.currentStreak();
        _days = Units.days(n);
        _goalText = "/ " + Units.vol(Store.dayGoal());
        _pctText = WaterLogic.percent(Store.total, Store.dayGoal()).toString() + "% " + _sOfGoal;
        _tipText = Lang.format(_sHold, [Units.vol(Store.bottle)]);
    }

    function onShow() as Void {
        _visible = true;
        Store.refreshDay();     // the one date check of this show (texts built in consumePending)
        consumePending();
    }

    // Shows what menus / notification actions left in Feedback (animation, notice).
    // Called on show, or directly when an action arrives with this screen visible.
    function consumePending() as Void {
        if (!_visible) {
            return;     // onShow will do it
        }
        var anim = Feedback.pendingAnim;
        var ml = Feedback.pendingNotice;
        _backUndo = !Feedback.pendingFromAction;
        Feedback.pendingFromAction = false;
        Feedback.pendingAnim = 0;
        Feedback.pendingNotice = 0;
        refreshTexts();
        if (anim != 0) {
            startAnim(anim, Store.lastBefore, ml);
        } else if (ml > 0) {
            showAdded(ml);
        } else {
            armTimer();         // the day was just checked in onShow
            WatchUi.requestUpdate();
        }
    }

    // Leaving the screen cancels everything; a pending animation is not replayed.
    function onHide() as Void {
        _visible = false;
        _timer.stop();
        _phase = HOLD_IDLE;
        if ((_press & WaterLogic.PRESS_DONE) == 0) {
            endPress();
        }
        _notice = null;
        _undoable = false;
        _anim = 0;
        _queue = 0;
        _afterAnim = 0;
    }

    // ---- Idle: day rollover with the app open ----

    // Nothing else uses the timer: one shot at the next local midnight + 2 s.
    // Also checks the day now (DST / time zone change / early fire re-arm here).
    private function armIdle() as Void {
        _timer.stop();
        if (Store.refreshDay()) {
            dayTurned();
        }
        armTimer();
    }

    private function armTimer() as Void {
        _timer.stop();
        var ct = System.getClockTime();
        _timer.start(method(:onTimer), WaterLogic.msToMidnight(ct.hour * 3600 + ct.min * 60 + ct.sec), false);
    }

    // New day: total 0, empty ring, streak recomputed, today's log cleared (by Store), notices cancelled.
    private function dayTurned() as Void {
        _notice = null;
        _undoable = false;
        refreshTexts();
        WatchUi.requestUpdate();
    }

    // ---- Adding (called by MainDelegate) ----

    // START / tap: Add water menu (always, also after the goal).
    function openAddWater() as Void {
        AddWaterMenu.open();
    }

    // Shortcut: + favorite bottle.
    function addShortcut() as Void {
        _timer.stop();
        _backUndo = true;
        var added = Feedback.add(Store.bottle);
        refreshTexts();
        if (added <= 0) {
            armIdle();      // TOTAL_MAX reached: nothing went in
            WatchUi.requestUpdate();
        } else if (Store.lastAnim != 0) {
            startAnim(Store.lastAnim, Store.lastBefore, added);
        } else {
            showAdded(added);
        }
    }

    // "+N ml" for NOTICE_MS (4 s); BACK or a tap on the lower band undoes it.
    private function showAdded(ml as Number) as Void {
        showNotice("+" + Units.vol(ml), Ui.SUCCESS, NOTICE_MS, true);
    }

    function isUndoable() as Boolean {
        return _undoable && _anim == 0;
    }

    // BACK undoes only additions made in the app; after a notification button,
    // BACK exits as usual and only a tap on the notice (or the Today list) undoes (CLAUDE.md).
    function isBackUndo() as Boolean {
        return isUndoable() && _backUndo;
    }

    // Undoes the addition shown in the notice: "-N ml" for 1 s, no vibration.
    function undoNotice() as Void {
        if (!isUndoable()) {
            return;
        }
        var ml = Store.undoLast();
        refreshTexts();
        if (ml > 0) {
            showNotice("-" + Units.vol(ml), Ui.TEXT_2, UNDONE_MS, false);
        } else {
            _notice = null;
            _undoable = false;
            armIdle();
            WatchUi.requestUpdate();
        }
    }

    // ---- Hold START (called by MainDelegate) ----

    function holdStart() as Void {
        _timer.stop();
        if (_notice != null) {
            _notice = null;
            _undoable = false;
            WatchUi.requestUpdate();
        }
        _phase = HOLD_PRESSED;
        _press = 0;             // new press cycle
        _timer.start(method(:onTimer), HOLD_PREVIEW_MS, false);
    }

    // Returns the phase at release time and resets the hold.
    function holdRelease() as HoldPhase {
        var p = _phase;
        _phase = HOLD_IDLE;
        if (p == HOLD_PRESSED) {
            _timer.stop();
            pressEvent(WaterLogic.PRESS_REL);
            if (_press == WaterLogic.PRESS_REL) {
                // onSelect not seen yet: wait a little for it, then open anyway.
                _timer.start(method(:onTimer), PRESS_WAIT_MS, false);
            }
        } else if (p == HOLD_PREVIEW) {
            endPress();         // 0.5-1.5 s: cancelled
            armIdle();
            WatchUi.requestUpdate();
        } else if (p == HOLD_DONE) {
            endPress();
            restartNotice();    // the undo window counts from the release (B2)
        }
        return p;
    }

    // onSelect from START. true = consumed by the press cycle (or a late duplicate).
    function pressSelect() as Boolean {
        if ((_press & WaterLogic.PRESS_DONE) == 0) {
            pressEvent(WaterLogic.PRESS_SEL);
            return true;
        }
        return System.getTimer() - _pressEnd < PRESS_ABSORB_MS;
    }

    // A START that only skipped an animation: its late onSelect must not open the menu.
    function absorbPress() as Void {
        endPress();
    }

    private function endPress() as Void {
        _press = WaterLogic.PRESS_DONE;
        _pressEnd = System.getTimer();
    }

    private function pressEvent(ev as Number) as Void {
        var r = WaterLogic.pressStep(_press, ev);
        if ((r & WaterLogic.PRESS_OPEN) != 0) {
            endPress();
            _timer.stop();
            armIdle();
            openAddWater();
        } else {
            _press = r;
        }
    }

    // Touch hold released: the undo window counts from here too (B2).
    function touchReleased() as Void {
        restartNotice();
    }

    private function restartNotice() as Void {
        var n = _notice;
        if (n != null && _undoable && _anim == 0) {
            showNotice(n, _noticeColor, NOTICE_MS, true);
        }
    }

    function isHolding() as Boolean {
        return _phase == HOLD_PRESSED || _phase == HOLD_PREVIEW;
    }

    // ---- Animations (spec 07) ----

    function isAnimating() as Boolean {
        return _anim != 0;
    }

    // Skips every queued animation; the undo notice of the addition follows.
    function stopAnim() as Void {
        if (_anim != 0) {
            _timer.stop();
            _anim = 0;
            _queue = 0;
            animDone();
        }
    }

    private function startAnim(flags as Number, before as Number, added as Number) as Void {
        _timer.stop();
        _notice = null;
        _undoable = false;
        _queue = flags;
        _from = before;
        _afterAnim = added;
        nextAnim();
    }

    private function animDone() as Void {
        _line1 = "";
        _line2 = "";
        var ml = _afterAnim;
        _afterAnim = 0;
        if (ml > 0) {
            showAdded(ml);
        } else {
            armIdle();
            WatchUi.requestUpdate();
        }
    }

    private function nextAnim() as Void {
        _anim = WaterLogic.nextAnim(_queue);
        _queue &= ~_anim;
        if (_anim == 0) {
            animDone();
            return;
        }
        if (_anim == WaterLogic.ANIM_GOAL) {
            _line1 = WatchUi.loadResource(Rez.Strings.GoalReached) as String;
            _line2 = Lang.format(WatchUi.loadResource(Rez.Strings.AnimGoalToday) as String, [Units.vol(Store.total)]);
        } else if (_anim == WaterLogic.ANIM_BEST) {
            var n = Store.best;
            _line1 = WatchUi.loadResource(Rez.Strings.AnimBestTitle) as String;
            _line2 = Units.days(n);
        } else {
            // Milestone (spec 07 C): "30 days" or the 100 L volume label.
            _line1 = WatchUi.loadResource(Rez.Strings.AnimMedalTitle) as String;
            _line2 = (_anim == WaterLogic.ANIM_MEDAL_SEQ)
                ? Units.days(Store.lastMedalDays)
                : Units.summary(WaterLogic.MEDAL_VOL_ML);
        }
        _frame = 1;
        Feedback.animCue(_anim);    // one cue at the start of each animation
        _timer.start(method(:onTimer), FRAME_MS, true);
        WatchUi.requestUpdate();
    }

    private function animStep() as Void {
        if (_frame < FRAMES) {
            _frame++;
            WatchUi.requestUpdate();
        } else if (_frame == FRAMES) {
            // Still phase: one single timer, one redraw.
            _frame = FRAME_STILL;
            _timer.stop();
            // The last one rests 2 s; before another one, goal 1 s, the others 1.5 s.
            var pause = 2000;
            if (_queue != 0) {
                pause = (_anim == WaterLogic.ANIM_GOAL) ? 1000 : 1500;
            }
            _timer.start(method(:onTimer), pause, false);
            WatchUi.requestUpdate();
        } else {
            _timer.stop();
            nextAnim();
        }
    }

    function onTimer() as Void {
        if (_anim != 0) {
            animStep();
        } else if (_phase == HOLD_PRESSED) {
            _phase = HOLD_PREVIEW;
            WatchUi.requestUpdate();
            _timer.start(method(:onTimer), HOLD_ADD_MS, false);
        } else if (_phase == HOLD_PREVIEW) {
            _phase = HOLD_DONE;
            addShortcut();
        } else if (_press == WaterLogic.PRESS_REL) {
            pressEvent(WaterLogic.PRESS_TIMEOUT);
        } else if (_notice != null) {
            _notice = null;
            _undoable = false;
            armIdle();
            WatchUi.requestUpdate();
        } else {
            armIdle();      // midnight one-shot: checks the day and re-arms
        }
    }

    private function showNotice(text as String, color as Number, ms as Number, undoable as Boolean) as Void {
        _timer.stop();
        _notice = text;
        _noticeColor = color;
        _undoable = undoable;
        _timer.start(method(:onTimer), ms, false);
        WatchUi.requestUpdate();
    }

    // ---- Drawing ----

    function onUpdate(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var r = (w < h ? w : h) / 2;

        dc.setColor(Ui.BG, Ui.BG);
        dc.clear();
        Ui.antiAlias(dc);

        if (_anim != 0) {
            drawAnim(dc, w, h, cx, r);
            return;
        }

        var total = Store.total;
        var goal = Store.dayGoal();
        var reached = total >= goal;

        drawRing(dc, cx, h / 2, r, reached ? 360 : ringDeg(total, goal), reached);
        if (!reached) {
            drawPace(dc, w, h / 2, r, goal);
        }

        // Streak
        Ui.drawFit(dc, cx, Ui.pct(h, 0.19), _sStreakLabel, Graphics.FONT_XTINY, Ui.pct(w, 0.55), Ui.TEXT_2);
        Ui.drawFit(dc, cx, Ui.pct(h, 0.29), _days, Graphics.FONT_SMALL, Ui.pct(w, 0.71), Ui.STREAK);

        // Total in the display unit (digits only), no ceiling.
        var totalStr = Units.volNum(total).toString();
        var numFont = Graphics.FONT_NUMBER_MEDIUM;
        // Too wide, or too tall to keep clear of the goal line 16% below (218 px, spec 01
        // v1.1.0): one step down.
        if (dc.getTextWidthInPixels(totalStr, numFont) > Ui.pct(w, 0.80)
                || (Ui.ink(numFont) + Ui.ink(Graphics.FONT_SMALL)) / 2 > Ui.pct(h, 0.16)) {
            numFont = Graphics.FONT_NUMBER_MILD;
        }
        dc.setColor(Ui.TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, Ui.pct(h, 0.44), numFont, totalStr, Ui.CENTER);

        // Goal
        Ui.drawFit(dc, cx, Ui.pct(h, 0.60), _goalText,
            Graphics.FONT_SMALL, Ui.pct(w, 0.85), Ui.TEXT_2);

        // 71% line: notice > hold preview > first-run tip > percentage
        var y71 = Ui.pct(h, 0.71);
        var max71 = Ui.pct(w, 0.72);
        var notice = _notice;
        if (notice != null) {
            Ui.drawFit(dc, cx, y71, notice, Graphics.FONT_MEDIUM, max71, _noticeColor);
        } else if (_phase == HOLD_PREVIEW) {
            Ui.drawFit(dc, cx, y71, "+" + Units.vol(Store.bottle), Graphics.FONT_MEDIUM, max71, Ui.TRACK);
        } else if (!Store.tipSeen) {
            Ui.drawFit(dc, cx, y71, _tipText, Graphics.FONT_TINY, max71, Ui.WATER);
        } else {
            Ui.drawFit(dc, cx, y71, _pctText, Graphics.FONT_TINY, max71, reached ? Ui.SUCCESS : Ui.WATER);
        }

        // 82%: "BACK to undo" during the notice, otherwise "More" + arrow.
        var y82 = Ui.pct(h, 0.82);
        var max82 = Ui.pct(w, _undoable ? 0.58 : 0.52);   // undo hints are longer than "More"
        if (_undoable) {
            Ui.drawFit(dc, cx, y82, _backUndo ? _sUndo : _sUndoMenu, Graphics.FONT_XTINY, max82, Ui.TEXT_2);
        } else {
            Ui.drawFit(dc, cx, y82, _sMore, Graphics.FONT_XTINY, max82, Ui.TEXT_2);
            Ui.drawTriangle(dc, cx, Ui.pct(h, 0.89), Ui.pct(w, 0.05), Ui.pct(h, 0.025), false, Ui.TEXT_2);
        }
    }

    private function ringDeg(total as Number, goal as Number) as Number {
        if (total <= 0 || goal <= 0) {
            return 0;
        }
        var deg = (360 * total) / goal;
        if (deg < 1) {
            deg = 1;
        }
        return deg > 360 ? 360 : deg;
    }

    // Track + progress arc from 12 o'clock clockwise; full = whole circle in SUCCESS.
    private function drawRing(dc as Graphics.Dc, cx as Number, cy as Number, r as Number,
            deg as Number, full as Boolean) as Void {
        var pen = Ui.pct(r, 0.07);
        if (pen < 4) {
            pen = 4;
        }
        var radius = r - pen / 2 - Ui.pct(r, 0.01);
        dc.setPenWidth(pen);
        if (full) {
            dc.setColor(_anim != 0 ? Ui.SUCCESS : _full, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(cx, cy, radius);
        } else {
            dc.setColor(_track, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(cx, cy, radius);
            if (deg > 0) {
                dc.setColor(Ui.WATER, Graphics.COLOR_TRANSPARENT);
                dc.drawArc(cx, cy, radius, Graphics.ARC_CLOCKWISE, 90, 90 - deg);
            }
        }
        dc.setPenWidth(1);
    }

    // Pace marker (spec 01, 0.6.0): short radial line where the ring would be on pace now.
    // Only inside the reminder window and away from 12 o'clock (first / last 3% of the
    // turn, where it would sit on the start of the arc). No timer: computed per redraw.
    private function drawPace(dc as Graphics.Dc, w as Number, cy as Number, r as Number, goal as Number) as Void {
        var ct = System.getClockTime();
        var p = Reminder.paceAt(goal, ct.hour * 60 + ct.min, [Store.effStart(), Store.effEnd(), Store.intervalMin()]);
        if (p < 0 || p * 100 < goal * 3 || p * 100 > goal * 97) {
            return;
        }
        var a = Math.toRadians(90.0 - 360.0 * p / goal);
        var c = Math.cos(a);
        var sn = Math.sin(a);
        var pen = Ui.pct(w, 0.011);         // 5 px at 454 / 466 (spec 01, 1.1.0)
        var minPen = _amoled ? 2 : 3;       // MIP: solid and thick enough to read
        dc.setPenWidth(pen < minPen ? minPen : pen);
        dc.setColor(Ui.TEXT, Graphics.COLOR_TRANSPARENT);
        var cx = w / 2;
        dc.drawLine(cx + (r * 0.90 * c).toNumber(), cy - (r * 0.90 * sn).toNumber(),
            cx + (r * 0.99 * c).toNumber(), cy - (r * 0.99 * sn).toNumber());
        dc.setPenWidth(1);
    }

    private function drawAnim(dc as Graphics.Dc, w as Number, h as Number, cx as Number, r as Number) as Void {
        var f = _frame;
        var goal = Store.dayGoal();
        if (_anim == WaterLogic.ANIM_GOAL && f < FRAMES) {
            var d0 = ringDeg(_from, goal);
            drawRing(dc, cx, h / 2, r, d0 + (360 - d0) * f / FRAMES, false);
        } else if (_anim == WaterLogic.ANIM_GOAL || Store.total >= goal) {
            drawRing(dc, cx, h / 2, r, 360, true);
        } else {
            drawRing(dc, cx, h / 2, r, ringDeg(Store.total, goal), false);  // 100 L without the goal
        }
        var col = Ui.STREAK;
        if (_anim == WaterLogic.ANIM_GOAL) {
            drawDrop(dc, w, h, cx, f);
            col = Ui.SUCCESS;
        } else if (_anim == WaterLogic.ANIM_BEST) {
            drawRecord(dc, w, h, cx, f);
        } else {
            col = (_anim == WaterLogic.ANIM_MEDAL_SEQ) ? Ui.STREAK : Ui.WATER;
            drawMedalAnim(dc, w, h, cx, f, col);
        }
        Ui.drawFit(dc, cx, Ui.pct(h, 0.66), _line1, Graphics.FONT_SMALL, Ui.pct(w, 0.78), col);
        Ui.drawFit(dc, cx, Ui.pct(h, 0.77), _line2, Graphics.FONT_TINY, Ui.pct(w, 0.66), Ui.TEXT_2);
    }

    // Drop filling up 20% per frame; check mark from frame 5.
    private function drawDrop(dc as Graphics.Dc, w as Number, h as Number, cx as Number, f as Number) as Void {
        var R = Ui.pct(w < h ? w : h, 0.12);
        var cy = Ui.pct(h, 0.44);
        var tip = cy - 2 * R;
        var tx = (R * 0.866).toNumber();
        var ty = cy - R / 2;
        var bottom = cy + R;
        var level = bottom - (3 * R * (f > FRAMES ? FRAMES : f)) / FRAMES;

        dc.setColor(Ui.WATER, Graphics.COLOR_TRANSPARENT);
        dc.setClip(cx - R - 2, level, 2 * R + 4, bottom - level + 2);
        dc.fillCircle(cx, cy, R);
        dc.fillPolygon([[cx, tip], [cx + tx, ty], [cx - tx, ty]]);
        dc.clearClip();

        // Outline: lower arc between the tangent points + two lines to the tip.
        var pen = Ui.pct(w, 0.02);
        if (pen < 2) {
            pen = 2;
        }
        dc.setPenWidth(pen);
        dc.drawArc(cx, cy, R, Graphics.ARC_COUNTER_CLOCKWISE, 150, 30);
        dc.drawLine(cx + tx, ty, cx, tip);
        dc.drawLine(cx - tx, ty, cx, tip);
        dc.setPenWidth(1);

        if (f >= FRAMES) {
            Ui.drawCheck(dc, cx, cy, Ui.pct(w, 0.10), Ui.TEXT);
        }
    }

    // Flame growing (0.4 / 0.7 / 1.0) then rays A, B, A+B.
    private function drawRecord(dc as Graphics.Dc, w as Number, h as Number, cx as Number, f as Number) as Void {
        Ui.drawFlame(dc, cx, Ui.pct(h, 0.56), h * 0.32 * frameScale(f));
        drawRays(dc, w, h, cx, f, Ui.STREAK);
    }

    private function frameScale(f as Number) as Float {
        return (f == 1) ? 0.4 : ((f == 2) ? 0.7 : 1.0);
    }

    // Milestone (spec 07 C): medal at (50%, 40%), R = 16% of the screen, growing like
    // the flame; the number appears on frame 3; then the same rays as the record.
    private function drawMedalAnim(dc as Graphics.Dc, w as Number, h as Number, cx as Number,
            f as Number, col as Number) as Void {
        var R = (Ui.pct(w < h ? w : h, 0.16) * frameScale(f)).toNumber();
        var text = null;
        var font = Graphics.FONT_NUMBER_MILD;
        if (_anim == WaterLogic.ANIM_MEDAL_SEQ && f >= 3) {
            text = Store.lastMedalDays.toString();
            font = Ui.medalNumberFont(dc, text, Ui.large(w) ? Graphics.FONT_NUMBER_MEDIUM : Graphics.FONT_NUMBER_MILD,
                (R * 1.4).toNumber());
        }
        Ui.drawMedal(dc, cx, Ui.pct(h, 0.40), R, col, text, font, true, _anim == WaterLogic.ANIM_MEDAL_VOL);
        drawRays(dc, w, h, cx, f, col);
    }

    // Rays around (50%, 40%): frame 4 set A, frame 5 set B, still phase both. No ray may
    // reach line 1 (tester B1): each ray ends at least 2% of the height above the top of
    // the line-1 text; one that would get too short (the bottom one on 260 px) is not drawn.
    private function drawRays(dc as Graphics.Dc, w as Number, h as Number, cx as Number, f as Number,
            col as Number) as Void {
        if (f < 4) {
            return;
        }
        var cy = Ui.pct(h, 0.40);
        var r0 = w * 0.22;
        var r1 = w * 0.27;
        var maxDown = Ui.pct(h, 0.66) - dc.getFontHeight(Graphics.FONT_SMALL) / 2 - Ui.pct(h, 0.02) - cy;
        var pen = Ui.pct(w, 0.015);
        dc.setPenWidth(pen < 2 ? 2 : pen);
        dc.setColor(col, Graphics.COLOR_TRANSPARENT);
        // f 4: set A (0, 90, 180, 270); f 5: set B (45, ...); still: both.
        var first = (f == 5) ? 1 : 0;
        var stepK = (f == FRAME_STILL) ? 1 : 2;
        for (var k = first; k < 8; k += stepK) {
            var dir = RAYS[k] as Array<Float>;
            var c = dir[0];
            var s = dir[1];
            var end = r1;
            if (s < 0 && -s * end > maxDown) {
                end = maxDown / -s;
            }
            if (end - r0 < w * 0.02) {
                continue;
            }
            dc.drawLine(cx + (r0 * c).toNumber(), cy - (r0 * s).toNumber(),
                cx + (end * c).toNumber(), cy - (end * s).toNumber());
        }
        dc.setPenWidth(1);
    }
}
