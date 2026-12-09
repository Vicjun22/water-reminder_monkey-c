import Toybox.Lang;

// Build-time capabilities chosen per device in monkey.jungle (never by device ID in code).
// Default for any device: `sounds` is excluded, so the app has no sounds.
// Devices listed in monkey.jungle with `excludeAnnotations = no_sounds` get the
// "App sounds" setting. See docs/extending.md.
(:sounds)
module Caps {
    const SOUNDS = true;
}

(:no_sounds)
module Caps {
    const SOUNDS = false;
}
