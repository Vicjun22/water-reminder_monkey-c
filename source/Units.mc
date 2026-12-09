import Toybox.Lang;
import Toybox.WatchUi;

// Display units for the app (spec 11). Stored values never change:
// water always in ml, weight in tenths of kg. Read once when the app opens.
module Units {

    const QUICK_ML = [100, 150, 200, 250, 300, 500, 750];
    const QUICK_OZ = [8, 12, 16, 20, 24];
    // Most used size, shown right after the favorite (beta review): 250 ml / 8 oz.
    const COMMON_ML = 250;
    const COMMON_OZ = 8;

    var imp as Boolean = false;
    var _vol as String = "";
    var _wt as String = "";
    var _l as String = "";
    var _sep as String = "";
    var _dayOne as String = "";
    var _daysMany as String = "";

    // Loads every unit string once per app start / units change (audit P3-2).
    function init() as Void {
        imp = Reminder.imperial();
        _vol = Reminder.volUnit(imp);
        _wt = WatchUi.loadResource(imp ? Rez.Strings.UnitLb : Rez.Strings.UnitKg) as String;
        _l = WatchUi.loadResource(Rez.Strings.UnitL) as String;
        _sep = WatchUi.loadResource(Rez.Strings.DecimalSep) as String;
        _dayOne = WatchUi.loadResource(Rez.Strings.StreakDaysOne) as String;
        _daysMany = WatchUi.loadResource(Rez.Strings.StreakDaysMany) as String;
    }

    // "1 day" / "8 days" (the single plural rule of the app).
    function days(n as Number) as String {
        return (n == 1) ? _dayOne : Lang.format(_daysMany, [n]);
    }

    function volUnit() as String {
        return _vol;
    }

    function volNum(ml as Number) as Number {
        return Reminder.volNum(ml, imp);
    }

    // "500 ml" / "17 oz"
    function vol(ml as Number) as String {
        return volNum(ml).toString() + " " + _vol;
    }

    // Summaries (spec 08 page 5, milestones): "3,4 L", from 100 L whole liters ("123 L");
    // imperial "115 oz".
    function summary(ml as Number) as String {
        if (imp) {
            return vol(ml);
        }
        var dl = (ml + 50) / 100;
        if (dl >= 1000) {
            return ((ml + 500) / 1000).toString() + " " + _l;
        }
        return GlanceFmt.dl(dl, _sep) + " " + _l;
    }

    // "70 kg" / "154 lb"
    function weight(dkg as Number) as String {
        return (imp ? WaterLogic.dkgToLb(dkg) : WaterLogic.dkgToKg(dkg)).toString() + " " + _wt;
    }

    function weightUnit() as String {
        return _wt;
    }

    // Display value -> stored value.
    function toMl(v as Number) as Number {
        return imp ? Reminder.ozToMl(v) : v;
    }

    function toDkg(v as Number) as Number {
        return imp ? WaterLogic.lbToDkg(v) : v * 10;
    }

    // Quick amounts in ml (menu ids), in the display grid.
    function quickMl() as Array<Number> {
        if (!imp) {
            return QUICK_ML;
        }
        var out = new Array<Number>[QUICK_OZ.size()];
        for (var i = 0; i < QUICK_OZ.size(); i++) {
            out[i] = Reminder.ozToMl(QUICK_OZ[i]);
        }
        return out;
    }
}
