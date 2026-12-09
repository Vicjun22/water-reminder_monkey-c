import Toybox.Lang;

// Watch face complication (0.6.0): today's progress in % of the goal.
// Called by the app (add, undo, reset, goal change, day rollover) and by the
// background on each temporal event. Any failure (no API, not allowed) is ignored.
(:background)
module Publish {

    const COMPLICATION_ID = 0;      // resources/complications: keep stable across versions

    function update(total as Number, goal as Number) as Void {
        if (!(Toybox has :Complications) || !(Toybox.Complications has :updateComplication)) {
            return;
        }
        try {
            var pct = (goal > 0 && total > 0) ? total * 100 / goal : 0;
            Toybox.Complications.updateComplication(COMPLICATION_ID, {
                :value => pct,
                :unit => "%"
            });
        } catch (e) {
        }
    }
}
