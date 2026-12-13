import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;

// Water additions with feedback (vibration, event sounds, notice/animation on the main screen).
module Feedback {

    enum Vibe {
        VIBE_SIMPLE,    // addition, "goal reached" notice
        VIBE_GOAL,      // goal crossed: 3 pulses
        VIBE_BEST       // new best streak or milestone: 2 long pulses
    }

    // Set by menus / notification actions, consumed by MainView.onShow (or
    // MainView.consumePending when the main screen is already visible).
    var pendingNotice as Number = 0;   // ml added (> 0), 0 = none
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
            pendingFromAction = false;
        }
    }

    // Cues at the start of an animation: vibration and, where supported, the sound
    // chosen for that event (goal, record or medal; spec 14). The watch settings are
    // read only when there is a sound to play.
    function animCue(anim as Number) as Void {
        var tone = Store.tones[WaterLogic.soundEvent(anim)];
        var c = WaterLogic.animCues(Store.vibration, tone, Caps.SOUNDS,
            Caps.SOUNDS && tone != WaterLogic.TONE_NONE && silenced());
        if ((c & WaterLogic.CUE_VIBE) != 0) {
            // Record and milestones: 2 long pulses; goal: 3 pulses (spec 07).
            vibrate(anim == WaterLogic.ANIM_GOAL ? VIBE_GOAL : VIBE_BEST);
        }
        if ((c & WaterLogic.CUE_TONE) != 0) {
            play(tone);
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

    // Watch tones off (Settings > Sounds warns about it). "== false": null-safe.
    function tonesOff() as Boolean {
        var ds = System.getDeviceSettings();
        return (ds has :tonesOn) && ds.tonesOn == false;
    }

    // Event sounds keep quiet with the watch tones off or with Do not disturb
    // (one read of the device settings; comparisons null-safe).
    function silenced() as Boolean {
        var ds = System.getDeviceSettings();
        return ((ds has :tonesOn) && ds.tonesOn == false)
            || ((ds has :doNotDisturb) && ds.doNotDisturb == true);
    }

    // Notes of a ToneProfile sound (spec 14, docs/sounds-1.2.0.md): pairs Hz, ms, all <= 1 s,
    // every note in the piezo-safe band 1500-4200 Hz. Built only when played, so nothing
    // stays on the heap. Classic, Alert and Bird imitate the system tones: TONE_SUCCESS and
    // TONE_CANARY are silent on the FR265 firmware (1.3.1), while ToneProfile plays on every
    // CUSTOM_TONES build.
    function melody(tone as Number) as Array<Number> {
        if (tone == WaterLogic.TONE_CLASSIC) {
            return [2093, 120, 3136, 220] as Array<Number>;
        } else if (tone == WaterLogic.TONE_ALERT) {
            return [3136, 120, 2093, 60, 3136, 120, 2093, 60, 3136, 200] as Array<Number>;
        } else if (tone == WaterLogic.TONE_BIRD) {
            return [3520, 40, 4186, 40, 3520, 40, 4186, 40, 3951, 40, 4186, 40, 3729, 60]
                as Array<Number>;
        } else if (tone == WaterLogic.TONE_FANFARE) {
            return [2093, 100, 2637, 100, 3136, 100, 4186, 350] as Array<Number>;
        } else if (tone == WaterLogic.TONE_DROP) {
            return [3136, 70, 4186, 70, 3136, 70, 2637, 200] as Array<Number>;
        } else if (tone == WaterLogic.TONE_VICTORY) {
            return [1568, 110, 2093, 110, 2637, 110, 3136, 110, 2637, 90, 3136, 450]
                as Array<Number>;
        }
        return [4186, 150, 3136, 150, 4186, 150, 3136, 450] as Array<Number>;   // Bell
    }

    // Plays a sound id (WaterLogic.TONE_*): only where the build enables app sounds,
    // never in the background. The callers decide about tones off / Do not disturb
    // (the preview in Settings > Sounds always plays: explicit request, no vibration).
    // On firmware without ToneProfile a melody (10-13) plays TONE_SUCCESS instead and
    // Classic / Alert / Bird play the system TONE_SUCCESS / TONE_ALERT_HI / TONE_CANARY.
    function play(tone as Number) as Void {
        if (!Caps.SOUNDS || !(Attention has :playTone)) {
            return;
        }
        // On CUSTOM_TONES builds every sound is a ToneProfile (system TONE_* may be silent
        // there: TONE_SUCCESS and TONE_CANARY on the FR265, 1.3.1).
        var profile = Caps.CUSTOM_TONES && tone >= WaterLogic.TONE_CLASSIC && (Attention has :ToneProfile);
        var custom = tone >= WaterLogic.TONE_FANFARE && tone <= WaterLogic.TONE_BELL;
        try {
            if (profile) {
                var m = melody(tone);
                var notes = [] as Array<Attention.ToneProfile>;
                for (var i = 0; i < m.size(); i += 2) {
                    notes.add(new Attention.ToneProfile(m[i], m[i + 1]));
                }
                Attention.playTone({ :toneProfile => notes });
            } else if (custom || tone == WaterLogic.TONE_CLASSIC) {
                Attention.playTone(Attention.TONE_SUCCESS);
            } else if (tone == WaterLogic.TONE_ALERT) {
                Attention.playTone(Attention.TONE_ALERT_HI);
            } else if (tone == WaterLogic.TONE_BIRD) {
                Attention.playTone(Attention.TONE_CANARY);
            }
        } catch (e) {
            // A device that refuses the tone stays silent; the vibration already happened.
        }
    }
}
