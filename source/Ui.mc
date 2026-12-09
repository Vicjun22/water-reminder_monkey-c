import Toybox.Graphics;
import Toybox.Lang;

// Palette and drawing helpers (design system 00). All sizes relative to the screen.
module Ui {

    const BG = 0x000000;
    const TEXT = 0xFFFFFF;
    const TEXT_2 = 0xAAAAAA;
    const TRACK = 0x555555;
    const TRACK_AMOLED = 0x333333;  // ring track on AMOLED only (less lit area); never on MIP
    const WATER = 0x00AAFF;
    const SUCCESS = 0x00FF55;
    const SUCCESS_RING_AMOLED = 0x00AA55;  // full ring at rest on AMOLED only (less lit); MIP keeps SUCCESS
    const STREAK = 0xFFAA00;

    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    // Screens >= 300 px use TINY for own-screen titles (390/416); 260 uses XTINY.
    function titleFont(dc as Graphics.Dc) as Graphics.FontDefinition {
        return (dc.getWidth() >= 300) ? Graphics.FONT_TINY : Graphics.FONT_XTINY;
    }

    // Steps a text font down (MEDIUM -> SMALL -> TINY -> XTINY) until it fits maxW.
    function fitFont(dc as Graphics.Dc, text as String, font as Graphics.FontDefinition, maxW as Number) as Graphics.FontDefinition {
        var f = font;
        while (dc.getTextWidthInPixels(text, f) > maxW) {
            if (f == Graphics.FONT_MEDIUM) {
                f = Graphics.FONT_SMALL;
            } else if (f == Graphics.FONT_SMALL) {
                f = Graphics.FONT_TINY;
            } else if (f == Graphics.FONT_TINY) {
                f = Graphics.FONT_XTINY;
            } else {
                break;
            }
        }
        return f;
    }

    // Draws text centered at (x, y) with fallback font so it fits maxW.
    function drawFit(dc as Graphics.Dc, x as Number, y as Number, text as String,
            font as Graphics.FontDefinition, maxW as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, fitFont(dc, text, font, maxW), text, CENTER);
    }

    // Isosceles triangle centered at (cx, cy); up = apex on top.
    function drawTriangle(dc as Graphics.Dc, cx as Number, cy as Number, w as Number, h as Number,
            up as Boolean, color as Number) as Void {
        var hw = w / 2;
        var hh = h / 2;
        var pts;
        if (up) {
            pts = [[cx, cy - hh], [cx + hw, cy + hh], [cx - hw, cy + hh]];
        } else {
            pts = [[cx - hw, cy - hh], [cx + hw, cy - hh], [cx, cy + hh]];
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(pts);
    }

    // V-shaped check mark centered at (x, y), width s.
    function drawCheck(dc as Graphics.Dc, x as Number, y as Number, s as Number, color as Number) as Void {
        var pen = s / 5;
        if (pen < 2) {
            pen = 2;
        }
        var half = s / 2;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen);
        dc.drawLine(x - half, y, x - half / 3, y + half * 2 / 3);
        dc.drawLine(x - half / 3, y + half * 2 / 3, x + half, y - half * 2 / 3);
        dc.setPenWidth(1);
    }

    // Flame outline (spec 07): x, y-up as fractions of the height H, base at (0, 0).
    const FLAME = [
        [0.0, 1.0], [0.18, 0.62], [0.32, 0.38], [0.35, 0.18], [0.25, 0.04], [0.0, 0.0],
        [-0.25, 0.04], [-0.35, 0.18], [-0.32, 0.38], [-0.12, 0.55], [-0.08, 0.75]
    ];

    // Flame of height hgt with its base at (cx, baseY): STREAK body + TEXT core.
    function drawFlame(dc as Graphics.Dc, cx as Number, baseY as Number, hgt as Float) as Void {
        dc.setColor(STREAK, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(flamePoints(cx, baseY, hgt));
        dc.setColor(TEXT, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(flamePoints(cx, baseY - (hgt * 0.03).toNumber(), hgt * 0.45));
    }

    function flamePoints(cx as Number, baseY as Number, hgt as Float) as Array<Graphics.Point2D> {
        var n = FLAME.size();
        var pts = new Array<Graphics.Point2D>[n];
        for (var i = 0; i < n; i++) {
            var p = FLAME[i] as Array<Float>;
            pts[i] = [cx + (p[0] * hgt).toNumber(), baseY - (p[1] * hgt).toNumber()];
        }
        return pts;
    }

    // Percentage of a dimension, rounded.
    function pct(size as Number, p as Float) as Number {
        return (size * p + 0.5).toNumber();
    }

    function antiAlias(dc as Graphics.Dc) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
    }
}
