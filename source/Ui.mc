import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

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

    // Screens at least this wide (390 / 416) use the larger fonts and pens.
    const LARGE_W = 300;

    function large(w as Number) as Boolean {
        return w >= LARGE_W;
    }

    // 1 px outline on 260, 2 px on the large screens (selection, today ring).
    function thinPen(w as Number) as Number {
        return large(w) ? 2 : 1;
    }

    // Screen that needs burn-in protection (AMOLED), by capability.
    function amoled() as Boolean {
        var ds = System.getDeviceSettings();
        return (ds has :requiresBurnInProtection) && ds.requiresBurnInProtection;
    }

    // Screens >= 300 px use TINY for own-screen titles (390/416); 260 uses XTINY.
    function titleFont(dc as Graphics.Dc) as Graphics.FontDefinition {
        return large(dc.getWidth()) ? Graphics.FONT_TINY : Graphics.FONT_XTINY;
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

    // Milestone medal (spec 08 page 4, spec 07 C) centered at (x, y), radius R.
    // Lit: disc in `color`, inner ring BG at 0.8R, number in BG or drop in TEXT; on AMOLED
    // a thick ring (0.2R) with the number / drop in the same color (less lit area, P3-4).
    // Unlit: TRACK outline only, number / drop outline in TEXT_2 (MIP: no alpha).
    // text == null draws the drop (volume milestone).
    function drawMedal(dc as Graphics.Dc, x as Number, y as Number, R as Number, color as Number,
            text as String?, font as Graphics.FontType, lit as Boolean, drop as Boolean) as Void {
        if (R < 2) {
            R = 2;
        }
        var ink = TEXT_2;           // number / drop color
        var dropCol = TEXT_2;
        if (lit && amoled()) {
            var pen = (R * 0.2).toNumber();
            if (pen < 2) {
                pen = 2;
            }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(pen);
            dc.drawCircle(x, y, R - pen / 2);
            dc.setPenWidth(1);
            ink = color;
            dropCol = color;
        } else if (lit) {
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, R);
            dc.setColor(BG, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(1);
            dc.drawCircle(x, y, (R * 0.8).toNumber());
            ink = BG;
            dropCol = TEXT;
        } else {
            var pen = (dc.getWidth() * 0.01).toNumber();
            dc.setPenWidth(pen < 2 ? 2 : pen);
            dc.setColor(TRACK, Graphics.COLOR_TRANSPARENT);
            dc.drawCircle(x, y, R);
            dc.setPenWidth(1);
        }
        if (drop) {
            // Drop of height 0.9R (circle 0.3R), visually centered 5% of R below the center.
            var dr = (R * 0.3).toNumber();
            if (dr < 2) {
                dr = 2;
            }
            drawDrop(dc, x, y + (R * 0.2).toNumber(), dr, dropCol, lit);
        } else if (text != null) {
            dc.setColor(ink, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y, font, text, CENTER);
        }
    }

    // Drop (spec 07 geometry): circle of radius r at (cx, cy), tip at cy - 2r.
    function drawDrop(dc as Graphics.Dc, cx as Number, cy as Number, r as Number, color as Number,
            filled as Boolean) as Void {
        var tx = (r * 0.866).toNumber();
        var ty = cy - r / 2;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        if (filled) {
            dc.fillCircle(cx, cy, r);
            dc.fillPolygon([[cx, cy - 2 * r], [cx + tx, ty], [cx - tx, ty]]);
        } else {
            dc.setPenWidth(1);
            dc.drawArc(cx, cy, r, Graphics.ARC_COUNTER_CLOCKWISE, 150, 30);
            dc.drawLine(cx + tx, ty, cx, cy - 2 * r);
            dc.drawLine(cx - tx, ty, cx, cy - 2 * r);
        }
    }

    // Largest font from `first` down (number fonts, then text fonts) whose width fits maxW.
    function medalNumberFont(dc as Graphics.Dc, text as String, first as Graphics.FontDefinition,
            maxW as Number) as Graphics.FontDefinition {
        var fonts = [Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD, Graphics.FONT_SMALL,
            Graphics.FONT_TINY, Graphics.FONT_XTINY] as Array<Graphics.FontDefinition>;
        var f = Graphics.FONT_XTINY;
        var started = false;
        for (var i = 0; i < fonts.size(); i++) {
            if (fonts[i] == first) {
                started = true;
            }
            if (started) {
                f = fonts[i];
                if (dc.getTextWidthInPixels(text, f) <= maxW) {
                    return f;
                }
            }
        }
        return f;
    }

    // Approximate height of the glyphs of a font (digits / capitals): ascent minus
    // descent. getFontHeight includes the font's padding, which is large in number
    // fonts (fenix 7S, Venu 4), so it would trigger the size rules where nothing touches.
    function ink(font as Graphics.FontType) as Number {
        return Graphics.getFontAscent(font) - Graphics.getFontDescent(font);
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
