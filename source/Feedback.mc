import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;

// Water additions with feedback (vibration, app sounds, notice/animation on the main screen).
module Feedback {

    enum Vibe {
        VIBE_SIMPLE,    // addition, "goal reached" notice
        VIBE_GOAL,      // goal crossed: 3 pulses
        VIBE_BEST       // new best streak or milestone: 2 long pulses
    }

    // Set by menus / notification actions, consumed by MainView.onShow (or
    // MainView.consumePending when the main screen is already visible).
    var pendingNotice as Number = 0;   // ml added (> 0), 0 = none
    var pendingUndone as Number = 0;   // ml removed by Undo (> 0), 0 = none
    var pendingAnim as Number = 0;     // WaterLogic.ANIM_* flags
    var pendingFromAction as Boolean = false;  // added by a notification button

    // Adds (no cap at the goal). Returns the ml really added.
    // Vibrates here only when there is no animation (animations cue themselves).
    function add(ml as Number) as Number {
        return feedback(Store.addWater(ml));
    }

    function feedback(added as Number) as Number {
        if (added > 0 && Store.lastAnim == 0) {
            vibrate(Store.lastCrossed ? VIBE_GOAL : VIBE_SIMPLE);
        }
        return added;
    }

    // Addition from the Add water menu or the Custom picker: result shown by MainView.onShow.
    function addFromMenu(ml as Number) as Void {
        pending(add(ml));
    }

    // Notification action button (spec 09): adds the bottle once; result shown on the
    // main screen. Anything else (repeat, other day, body tap) is ignored.
    function addFromAction(data as Object?) as Boolean {
        var added = feedback(Store.takeAction(data));
        pending(added);
        if (added > 0) {
            pendingFromAction = true;
        }
        return added > 0;
    }

    function pending(added as Number) as Void {
        if (added > 0) {
            pendingAnim = Store.lastAnim;
            pendingNotice = added;
            pendingUndone = 0;
            pendingFromAction = false;
        }
    }

    // Undo from the Add water menu: no vibration (spec 01).
    function undoFromMenu() as Void {
        var ml = Store.undoLast();
        if (ml > 0) {
            pendingUndone = ml;
            pendingNotice = 0;
            pendingAnim = 0;
        }
    }

    // Cues at the start of an animation: vibration and, where supported, a tone.
    function animCue(anim as Number) as Void {
        var c = WaterLogic.animCues(Store.vibration, Store.sounds, Caps.SOUNDS);
        if ((c & WaterLogic.CUE_VIBE) != 0) {
            // Record and milestones: 2 long pulses; goal: 3 pulses (spec 07).
            vibrate(anim == WaterLogic.ANIM_GOAL ? VIBE_GOAL : VIBE_BEST);
        }
        if ((c & WaterLogic.CUE_TONE) != 0) {
            tone();
        }
    }

    function vibrate(kind as Vibe) as Void {
        if (!Store.vibration || !(Attention has :vibrate) || !System.getDeviceSettings().vibrateOn) {
            return;
        }
        var profile;
        if (kind == VIBE_GOAL) {
            profile = [
                new Attention.VibeProfile(100, 300),
                new Attention.VibeProfile(0, 150),
                new Attention.VibeProfile(100, 300),
                new Attention.VibeProfile(0, 150),
                new Attention.VibeProfile(100, 300)
            ];
        } else if (kind == VIBE_BEST) {
            profile = [
                new Attention.VibeProfile(100, 500),
                new Attention.VibeProfile(0, 200),
                new Attention.VibeProfile(100, 500)
            ];
        } else {
            profile = [new Attention.VibeProfile(50, 200)];
        }
        Attention.vibrate(profile);
    }

    // App sound: only where the build enables it (Caps.SOUNDS), never in the background.
    function tone() as Void {
        if (!Caps.SOUNDS || !Store.sounds || !(Attention has :playTone)) {
            return;
        }
        var ds = System.getDeviceSettings();
        if ((ds has :tonesOn) && !ds.tonesOn) {
            return;
        }
        Attention.playTone(Attention.TONE_SUCCESS);
    }
}
