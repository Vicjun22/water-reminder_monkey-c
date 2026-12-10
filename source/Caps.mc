import Toybox.Lang;

// Build-time capabilities chosen per device in monkey.jungle (never by device ID in code).
// Safe defaults for any new device: no app sounds, no custom melodies, page dots on the right,
// sounds starting as "No sound".
// See docs/extending.md.

// App sounds: `sounds` is excluded by default; devices with
// `excludeAnnotations = no_sounds` get Settings > Sounds (1.2.0: all but vivoactive 5/6).
(:sounds)
module Caps {
    const SOUNDS = true;
}

(:no_sounds)
module Caps {
    const SOUNDS = false;
}

// Custom melodies (Attention.ToneProfile, 1.2.0): `custom_tones` is excluded by default;
// only beeper devices known to play them exclude `no_custom_tones` (docs/sounds-1.2.0.md).
(:custom_tones)
module Caps {
    const CUSTOM_TONES = true;
}

(:no_custom_tones)
module Caps {
    const CUSTOM_TONES = false;
}

// Default of the three event sounds (1.2.0): `sound_default_on` is excluded by default
// ("No sound"); only builds that already had sounds in 1.1.0 (Forerunner) exclude
// `sound_default_off` and start with a sound.
(:sound_default_on)
module Caps {
    const SOUND_DEFAULT_ON = true;
}

(:sound_default_off)
module Caps {
    const SOUND_DEFAULT_ON = false;
}

// Page indicator side (spec 08): next to the buttons that change pages. Default right
// (`dots_left` excluded); devices with `excludeAnnotations = dots_right` get left.
(:dots_left)
module Caps {
    const DOTS_LEFT = true;
}

(:dots_right)
module Caps {
    const DOTS_LEFT = false;
}
