import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Input for GoalPickerView (specs 02, 04, 05, 06, 09).
// UP / swipe down: +step. DOWN / swipe up: -step. Holding UP / DOWN (or a finger on
// the upper / lower half) repeats, faster and faster. START or the check: confirm.
// BACK: cancel. Tapping the number does not confirm (beta review).
class GoalPickerDelegate extends WatchUi.BehaviorDelegate {

    private const KEY_WINDOW_MS = 1000;

    private var _view as GoalPickerView;
    private var _touch as Boolean;
    private var _enterDown as Boolean = false;
    private var _enterUpAt as Number = -1;
    private var _touchRepeat as Boolean = false;

    function initialize(view as GoalPickerView) {
        BehaviorDelegate.initialize();
        _view = view;
        _touch = System.getDeviceSettings().isTouchScreen;
    }

    function onKeyPressed(evt as WatchUi.KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == WatchUi.KEY_ENTER) {
            _enterDown = true;
        } else if (key == WatchUi.KEY_UP) {
            _view.startRepeat(1, false);
        } else if (key == WatchUi.KEY_DOWN) {
            _view.startRepeat(-1, false);
        }
        return false;
    }

    function onKeyReleased(evt as WatchUi.KeyEvent) as Boolean {
        var key = evt.getKey();
        if (key == WatchUi.KEY_ENTER) {
            // Only a press seen by this picker counts: the release of the key that
            // opened it (from a menu) must not arm a confirm (B6).
            if (_enterDown) {
                _enterUpAt = System.getTimer();
            }
            _enterDown = false;
        } else if (key == WatchUi.KEY_UP || key == WatchUi.KEY_DOWN) {
            _view.stopRepeat();
        }
        return false;
    }

    // START confirms (onSelect before or just after the release). Outside a press:
    // a tap on touch screens (onTap decides), the key on watches without touch.
    function onSelect() as Boolean {
        if (_enterDown || (_enterUpAt >= 0 && System.getTimer() - _enterUpAt < KEY_WINDOW_MS)
                || !_touch) {
            _enterUpAt = -1;
            _view.confirm();
            return true;
        }
        return false;
    }

    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        if (_view.repeatedRecently()) {
            return true;    // end of a finger hold, already applied
        }
        var xy = evt.getCoordinates();
        if (inCheck(xy[0], xy[1])) {
            _view.confirm();
            return true;
        }
        _view.adjust(xy[1] < System.getDeviceSettings().screenHeight / 2 ? 1 : -1);
        return true;
    }

    // Finger held on a half: repeat until it is lifted.
    function onHold(evt as WatchUi.ClickEvent) as Boolean {
        var xy = evt.getCoordinates();
        if (!inCheck(xy[0], xy[1])) {
            _touchRepeat = true;
            _view.startRepeat(xy[1] < System.getDeviceSettings().screenHeight / 2 ? 1 : -1, true);
        }
        return true;
    }

    function onRelease(evt as WatchUi.ClickEvent) as Boolean {
        if (_touchRepeat) {
            _touchRepeat = false;
            _view.stopRepeat();
        }
        return true;
    }

    // Check: circle radius 10% of the width at (87%, 29%).
    private function inCheck(x as Number, y as Number) as Boolean {
        var ds = System.getDeviceSettings();
        var dx = x - Ui.pct(ds.screenWidth, 0.87);
        var dy = y - Ui.pct(ds.screenHeight, 0.29);
        var cr = Ui.pct(ds.screenWidth, 0.10);
        return dx * dx + dy * dy <= cr * cr;
    }

    // Single steps; skipped when the key hold already repeated (no extra step at release).
    function onPreviousPage() as Boolean {
        if (!_view.repeatedRecently()) {
            _view.adjust(1);
        }
        return true;
    }

    function onNextPage() as Boolean {
        if (!_view.repeatedRecently()) {
            _view.adjust(-1);
        }
        return true;
    }

    function onMenu() as Boolean {
        return true;    // no action
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
