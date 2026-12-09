import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Input for the main screen (specs 01, 02, 07).
// START: short press -> Add water; hold 1.5 s -> + favorite bottle (preview at 0.5 s).
// The short press does not depend on the order of onKeyReleased / onSelect: the
// view's press cycle opens Add water on the second of the two (or on a timeout
// if onSelect never comes), exactly once. Taps reach onSelect too on touch devices:
// outside a press cycle those return false so onTap can route by position.
// During an animation any key press, tap, hold or swipe skips it and is consumed;
// releasing START after the 1.5 s shortcut does not skip.
// During the 4 s "+N ml" notice, BACK or a tap on the lower band (y >= 62%) undoes it.
class MainDelegate extends WatchUi.BehaviorDelegate {

    private const BACK_BLOCK_MS = 1000;   // after skipping an animation: BACK only (spec 01)
    private const HELD_MAX_MS = 3000;     // a lost release never blocks the screen

    private var _view as MainView;
    private var _touch as Boolean;
    private var _backBlockUntil as Number = 0;
    private var _touchHoldAt as Number = -1;  // touch hold in progress since (B3)
    private var _skipKey as Number = -1;      // key that skipped an animation, until released
    private var _skipAt as Number = 0;

    function initialize(view as MainView) {
        BehaviorDelegate.initialize();
        _view = view;
        _touch = System.getDeviceSettings().isTouchScreen;
    }

    function onKeyPressed(evt as WatchUi.KeyEvent) as Boolean {
        var key = evt.getKey();
        if (_view.isAnimating()) {
            _view.stopAnim();
            _skipKey = key;
            _skipAt = System.getTimer();
            _backBlockUntil = _skipAt + BACK_BLOCK_MS;
            if (key == WatchUi.KEY_ENTER) {
                _view.absorbPress();
            }
            return true;
        }
        if (key == WatchUi.KEY_ENTER && !_view.isHolding()) {
            _view.holdStart();
        }
        return false;
    }

    function onKeyReleased(evt as WatchUi.KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == _skipKey) {
            _skipKey = -1;
            _backBlockUntil = System.getTimer() + BACK_BLOCK_MS;
            if (key == WatchUi.KEY_ENTER) {
                _view.absorbPress();    // its late onSelect must not open the menu
            }
            return true;
        }
        if (key == WatchUi.KEY_ENTER) {
            _view.holdRelease();
        }
        return false;
    }

    // A key that skipped an animation is still down, or a touch hold is running.
    // Both expire (a lost release never makes the screen deaf).
    private function held() as Boolean {
        var now = System.getTimer();
        if (_skipKey >= 0 && now - _skipAt > HELD_MAX_MS) {
            _skipKey = -1;
        }
        if (_touchHoldAt >= 0 && now - _touchHoldAt > HELD_MAX_MS) {
            _touchHoldAt = -1;
        }
        return _skipKey >= 0 || _touchHoldAt >= 0;
    }

    // Skips a running animation; the input is consumed.
    private function skipped() as Boolean {
        if (_view.isAnimating()) {
            _view.stopAnim();
            _backBlockUntil = System.getTimer() + BACK_BLOCK_MS;
            return true;
        }
        return false;
    }

    function onSelect() as Boolean {
        if (held() || skipped()) {
            return true;
        }
        // Part of a START press cycle (before or after the release), or its late duplicate.
        if (_view.pressSelect() || _view.isHolding()) {
            return true;
        }
        // Outside a press cycle: a tap (touch screens decide in onTap); on a watch
        // without touch it can only be the key, so open directly.
        if (!_touch) {
            _view.openAddWater();
            return true;
        }
        return false;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        if (held() || skipped()) {
            return true;
        }
        var xy = evt.getCoordinates();
        var ds = System.getDeviceSettings();
        var w = ds.screenWidth;
        var h = ds.screenHeight;
        var r = (w < h ? w : h) / 2;
        var dx = xy[0] - w / 2;
        var dy = xy[1] - h / 2;
        // During the notice the lower band only undoes (it includes "More").
        // After a notification button "More" stays visible: only the notice line undoes.
        if (_view.isUndoable() && xy[1] >= Ui.pct(h, 0.62)
                && (_view.isBackUndo() || xy[1] < Ui.pct(h, 0.75))) {
            _view.undoNotice();
            return true;
        }
        var lim = Ui.pct(r, 0.6);
        if (dx * dx + dy * dy <= lim * lim) {
            _view.openAddWater();
            return true;
        }
        // "More" hint area at the bottom (text at 82%, arrow at 89%).
        if (xy[1] >= Ui.pct(h, 0.75) && dx.abs() <= Ui.pct(w, 0.30)) {
            OptionsMenu.open();
            return true;
        }
        return true;
    }

    function onHold(evt as WatchUi.ClickEvent) as Boolean {
        _touchHoldAt = System.getTimer();
        if (!skipped()) {
            _view.addShortcut();
        }
        return true;
    }

    function onRelease(evt as WatchUi.ClickEvent) as Boolean {
        if (_touchHoldAt >= 0) {
            _touchHoldAt = -1;
            _view.touchReleased();      // undo window counts from here (B2)
        }
        return true;
    }

    function onNextPage() as Boolean {
        if (!held() && !skipped()) {
            OptionsMenu.open();
        }
        return true;
    }

    function onMenu() as Boolean {
        if (!held() && !skipped()) {
            OptionsMenu.open();
        }
        return true;
    }

    function onPreviousPage() as Boolean {
        skipped();
        return true;    // UP: no action
    }

    // BACK always works: only the key that skipped an animation (and 1 s after it)
    // is swallowed, so a double BACK never undoes by mistake (B3, B5).
    function onBack() as Boolean {
        if (skipped()) {
            return true;
        }
        var now = System.getTimer();
        if ((_skipKey >= 0 && now - _skipAt <= HELD_MAX_MS) || now < _backBlockUntil) {
            return true;
        }
        if (_view.isBackUndo()) {
            _view.undoNotice();
            return true;
        }
        return false;   // system pops the last view: exits the app
    }
}
