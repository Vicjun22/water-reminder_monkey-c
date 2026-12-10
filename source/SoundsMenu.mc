import Toybox.Lang;
import Toybox.WatchUi;

// Settings > Sounds (1.2.0, spec 14): the sound of each celebration (goal, record, medal).
// Only on builds with Caps.SOUNDS. Item ids: WaterLogic.EV_* and SND_MUTED (warning).
class SoundsMenu extends WatchUi.Menu2 {

    static const SND_MUTED = 9;     // warning item: any id outside WaterLogic.EV_*

    private var _fresh as Boolean = true;   // sub-labels just built: the first onShow skips

    static function open() as Void {
        WatchUi.pushView(new SoundsMenu(), new SoundsDelegate(), WatchUi.SLIDE_LEFT);
    }

    // Name of a sound id (WaterLogic.TONE_*). The names follow WaterLogic.toneList(true).
    static function name(tone as Number) as String {
        var ids = [Rez.Strings.ToneNone, Rez.Strings.ToneClassic, Rez.Strings.ToneAlert,
            Rez.Strings.ToneBird, Rez.Strings.ToneFanfare, Rez.Strings.ToneDrop,
            Rez.Strings.ToneVictory, Rez.Strings.ToneBell] as Array<ResourceId>;
        var i = WaterLogic.toneList(true).indexOf(tone);
        return WatchUi.loadResource(ids[i < 0 ? 0 : i]) as String;
    }

    // Sub-label of Sounds in Settings, by priority: all "No sound" -> Off; watch tones
    // off -> "Tones off"; the same sound for all -> its name; otherwise On.
    static function summary() as String {
        var t = Store.tones;
        var same = (t[0] == t[1] && t[1] == t[2]);
        if (same && t[0] == WaterLogic.TONE_NONE) {
            return WatchUi.loadResource(Rez.Strings.SoundsOff) as String;
        }
        if (Feedback.tonesOff()) {
            return WatchUi.loadResource(Rez.Strings.SoundsMuted) as String;
        }
        return same ? name(t[0]) : WatchUi.loadResource(Rez.Strings.SoundsOn) as String;
    }

    // Choice of one event's sound (title = the event's label). Item ids = stable sound
    // ids; "Selected" marks the chosen one.
    static function openTone(event as Number, title as String) as Void {
        var menu = new WatchUi.Menu2({ :title => title });
        var list = WaterLogic.toneList(Caps.CUSTOM_TONES);
        var cur = Store.tones[event];
        for (var i = 0; i < list.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(name(list[i]),
                (list[i] == cur) ? Rez.Strings.SoundChosen : null, list[i], null));
        }
        MenuUtil.focus(menu, list.indexOf(cur));    // index in the list, not the id
        WatchUi.pushView(menu, new ToneDelegate(menu, event), WatchUi.SLIDE_LEFT);
    }

    function initialize() {
        Menu2.initialize({ :title => Rez.Strings.SetSounds });
        var labels = [Rez.Strings.SoundGoal, Rez.Strings.SoundBest, Rez.Strings.SoundMedal] as Array<ResourceId>;
        for (var e = WaterLogic.EV_GOAL; e <= WaterLogic.EV_MEDAL; e++) {
            addItem(new WatchUi.MenuItem(labels[e], name(Store.tones[e]), e, null));
        }
        // Watch tones are read when the menu opens (changing them means leaving the app).
        // The warning comes last, so the focus starts on the goal (spec 14).
        if (Feedback.tonesOff()) {
            addItem(new WatchUi.MenuItem(Rez.Strings.SoundsMuted, Rez.Strings.SoundsMutedSub, SND_MUTED, null));
        }
    }

    // Back from a choice menu: the event's sub-label shows the new sound.
    function onShow() as Void {
        Menu2.onShow();
        if (_fresh) {
            _fresh = false;
            return;
        }
        for (var e = WaterLogic.EV_GOAL; e <= WaterLogic.EV_MEDAL; e++) {
            MenuUtil.refresh(self, findItemById(e), name(Store.tones[e]));
        }
    }
}

class SoundsDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    // An event opens its choice menu; the warning item does nothing (like Version).
    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        var label = item.getLabel();
        if (id instanceof Number && id >= WaterLogic.EV_GOAL && id <= WaterLogic.EV_MEDAL && label != null) {
            SoundsMenu.openTone(id, label);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Selecting plays the preview, saves the choice, moves "Selected" and stays in the menu.
class ToneDelegate extends WatchUi.Menu2InputDelegate {

    private var _menu as WatchUi.Menu2;
    private var _event as Number;

    function initialize(menu as WatchUi.Menu2, event as Number) {
        Menu2InputDelegate.initialize();
        _menu = menu;
        _event = event;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (!(id instanceof Number)) {
            return;
        }
        Feedback.play(id);      // preview: always, even with tones off / Do not disturb
        var old = Store.tones[_event];
        if (id == old) {
            return;
        }
        try {
            Store.setTone(_event, id);
        } catch (e) {
            // Storage write failed: the choice still holds until the app closes.
        }
        var i = _menu.findItemById(old);
        var prev = (i >= 0) ? _menu.getItem(i) : null;
        if (prev != null) {
            prev.setSubLabel(null);
            _menu.updateItem(prev, i);
        }
        i = _menu.findItemById(id);
        if (i >= 0) {
            item.setSubLabel(Rez.Strings.SoundChosen);
            _menu.updateItem(item, i);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
