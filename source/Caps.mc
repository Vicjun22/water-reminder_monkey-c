import Toybox.Lang;

// Build-time capabilities chosen per device in monkey.jungle (never by device ID in code).
// Safe defaults for any new device: no app sounds, page dots on the right.
// See docs/extending.md.

// App sounds: `sounds` is excluded by default; devices with
// `excludeAnnotations = no_sounds` get the "App sounds" setting.
(:sounds)
module Caps {
    const SOUNDS = true;
}

(:no_sounds)
module Caps {
    const SOUNDS = false;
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

