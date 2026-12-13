import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

// Unit tests (build with -t, run with monkeydo ... /t).
(:test)
module WaterLogicTest {

    (:test)
    function testDayNumberEpoch(logger as Test.Logger) as Boolean {
        Test.assertEqual(WaterLogic.dayNumber(1970, 1, 1), 0);
        Test.assertEqual(WaterLogic.dayNumber(2000, 3, 1), 11017);
        return true;
    }

    (:test)
    function testDayNumberConsecutive(logger as Test.Logger) as Boolean {
        // Month end, year end, leap day, non-leap century rule.
        Test.assertEqual(WaterLogic.dayNumber(2026, 2, 1) - WaterLogic.dayNumber(2026, 1, 31), 1);
        Test.assertEqual(WaterLogic.dayNumber(2027, 1, 1) - WaterLogic.dayNumber(2026, 12, 31), 1);
        Test.assertEqual(WaterLogic.dayNumber(2028, 2, 29) - WaterLogic.dayNumber(2028, 2, 28), 1);
        Test.assertEqual(WaterLogic.dayNumber(2028, 3, 1) - WaterLogic.dayNumber(2028, 2, 29), 1);
        Test.assertEqual(WaterLogic.dayNumber(2100, 3, 1) - WaterLogic.dayNumber(2100, 2, 28), 1);
        Test.assertEqual(WaterLogic.dayNumber(2027, 1, 1) - WaterLogic.dayNumber(2026, 1, 1), 365);
        return true;
    }

    (:test)
    function testGoalFromWeight(logger as Test.Logger) as Boolean {
        // Weight in tenths of kg (v3).
        Test.assertEqual(WaterLogic.goalFromWeight(700), 2450);
        Test.assertEqual(WaterLogic.goalFromWeight(710), 2500);   // 2485 -> 2500
        Test.assertEqual(WaterLogic.goalFromWeight(300), 1050);
        Test.assertEqual(WaterLogic.goalFromWeight(1710), 6000);  // 5985 -> 6000
        Test.assertEqual(WaterLogic.goalFromWeight(2000), 6000);  // capped
        Test.assertEqual(WaterLogic.goalFromWeight(699), 2450);   // 154 lb = 69.9 kg -> 2446.5
        return true;
    }

    (:test)
    function testStreakAfterGoal(logger as Test.Logger) as Boolean {
        var today = 20000;
        Test.assertEqual(WaterLogic.streakAfterGoal(today, 4, today - 1), 5); // continues
        Test.assertEqual(WaterLogic.streakAfterGoal(today, 4, today), 4);     // already counted
        Test.assertEqual(WaterLogic.streakAfterGoal(today, 4, today - 3), 1); // gap of days
        Test.assertEqual(WaterLogic.streakAfterGoal(today, 0, -1), 1);        // never met
        return true;
    }

    (:test)
    function testCurrentStreak(logger as Test.Logger) as Boolean {
        var today = 20000;
        Test.assertEqual(WaterLogic.currentStreak(today, 5, today), 5);
        Test.assertEqual(WaterLogic.currentStreak(today, 5, today - 1), 5);
        Test.assertEqual(WaterLogic.currentStreak(today, 5, today - 2), 0);  // app closed for days
        Test.assertEqual(WaterLogic.currentStreak(today, 5, today + 1), 5);  // time zone moved back
        Test.assertEqual(WaterLogic.currentStreak(today, 5, today + 2), 0);  // invalid future date
        Test.assertEqual(WaterLogic.currentStreak(today, 5, 0x7FFFFFFF), 0);
        Test.assertEqual(WaterLogic.currentStreak(today, 0, -1), 0);
        return true;
    }

    (:test)
    function testNewDayAndPercent(logger as Test.Logger) as Boolean {
        Test.assert(WaterLogic.isNewDay(100, 101));
        Test.assert(WaterLogic.isNewDay(100, 110));
        Test.assert(!WaterLogic.isNewDay(100, 100));
        Test.assert(!WaterLogic.isNewDay(100, 99));   // keep total if the date goes back 1 day
        Test.assert(WaterLogic.isNewDay(100, 98));    // > 1 day in the future: invalid, reset
        Test.assert(WaterLogic.isNewDay(0x7FFFFFFF, 100));
        Test.assertEqual(WaterLogic.percent(1250, 2500), 50);
        Test.assertEqual(WaterLogic.percent(3500, 2500), 140);  // real value, no ceiling
        Test.assertEqual(WaterLogic.percent(10, 0), 0);
        Test.assertEqual(WaterLogic.clamp(7, 1, 5), 5);
        return true;
    }

    // ---- Etapa 2 ----

    (:test)
    function testNoCapAndLog(logger as Test.Logger) as Boolean {
        Test.assertEqual(WaterLogic.addable(2400, 750), 750);       // passes the goal
        Test.assertEqual(WaterLogic.addable(99900, 500), 99);       // TOTAL_MAX only
        Test.assertEqual(WaterLogic.addable(99999, 500), 0);
        Test.assertEqual(WaterLogic.addable(0, -5), 0);
        // Encoding: minute x 65536 + ml.
        var e = WaterLogic.logEntry(845, 250);
        Test.assertEqual(WaterLogic.logMin(e), 845);
        Test.assertEqual(WaterLogic.logMl(e), 250);
        Test.assertEqual(WaterLogic.logMin(WaterLogic.logEntry(5000, 10)), WaterLogic.LOG_UNKNOWN);
        // 31st entry: the oldest leaves the list.
        var lg = [] as Array<Number>;
        for (var i = 1; i <= 31; i++) {
            lg = WaterLogic.pushLog(lg, WaterLogic.logEntry(i, i * 10));
        }
        Test.assertEqual(lg.size(), 30);
        Test.assertEqual(WaterLogic.logMl(lg[0]), 20);
        Test.assertEqual(WaterLogic.logMl(lg[29]), 310);
        // Storage validation: bad entries dropped, never more than the total.
        var c = WaterLogic.cleanLog([WaterLogic.logEntry(1, 100), "x", -3, 0,
            1441 * 65536 + 5, WaterLogic.logEntry(2, 250)], 2000);
        Test.assertEqual(c.size(), 2);
        Test.assertEqual(WaterLogic.cleanLog([WaterLogic.logEntry(1, 300), WaterLogic.logEntry(2, 300),
            WaterLogic.logEntry(3, 300)], 650).size(), 2);
        Test.assertEqual(WaterLogic.cleanLog("bad", 1000).size(), 0);
        Test.assertEqual(WaterLogic.cleanLog(null, 1000).size(), 0);
        // 0.x undo stack -> entries with unknown time.
        var m = WaterLogic.logFromUndo([700, "y", 500], 1200);
        Test.assertEqual(m.size(), 2);
        Test.assertEqual(WaterLogic.logMin(m[1]), WaterLogic.LOG_UNKNOWN);
        Test.assertEqual(WaterLogic.logMl(m[1]), 500);
        Test.assertEqual(WaterLogic.logFromUndo(null, 100).size(), 0);
        // Find: newest occurrence.
        var d = [WaterLogic.logEntry(1, 100), WaterLogic.logEntry(1, 100), WaterLogic.logEntry(2, 5)];
        Test.assertEqual(WaterLogic.logFind(d, WaterLogic.logEntry(1, 100)), 1);
        Test.assertEqual(WaterLogic.logFind(d, WaterLogic.logEntry(9, 100)), -1);
        Test.assertEqual(WaterLogic.logSum(d), 205);
        return true;
    }

    (:test)
    function testRecordAndAnimFlags(logger as Test.Logger) as Boolean {
        var G = WaterLogic.ANIM_GOAL;
        var B = WaterLogic.ANIM_BEST;
        Test.assert(!WaterLogic.isNewRecord(0, 1));   // first day is not a record
        Test.assert(WaterLogic.isNewRecord(1, 2));
        Test.assert(!WaterLogic.isNewRecord(5, 5));
        Test.assertEqual(WaterLogic.animFlags(true, false, 0, 1, 0), G);
        Test.assertEqual(WaterLogic.animFlags(true, false, 3, 4, 0), G | B);
        Test.assertEqual(WaterLogic.animFlags(true, true, 3, 4, 0), 0);   // already shown today
        Test.assertEqual(WaterLogic.animFlags(false, false, 3, 4, 0), 0);
        // Order: goal first, then record; each animation gets its own cue.
        Test.assertEqual(WaterLogic.nextAnim(G | B), G);
        Test.assertEqual(WaterLogic.nextAnim(B), B);
        Test.assertEqual(WaterLogic.nextAnim(0), 0);
        return true;
    }

    (:test)
    function testAnimCues(logger as Test.Logger) as Boolean {
        var V = WaterLogic.CUE_VIBE;
        var T = WaterLogic.CUE_TONE;
        var C = WaterLogic.TONE_CLASSIC;
        var N = WaterLogic.TONE_NONE;
        Test.assertEqual(WaterLogic.animCues(true, C, true, false), V | T);
        Test.assertEqual(WaterLogic.animCues(true, C, false, false), V);   // device without app sounds
        Test.assertEqual(WaterLogic.animCues(false, WaterLogic.TONE_BELL, true, false), T);
        Test.assertEqual(WaterLogic.animCues(true, N, true, false), V);    // "No sound"
        Test.assertEqual(WaterLogic.animCues(true, C, true, true), V);     // tones off / Do not disturb
        Test.assertEqual(WaterLogic.animCues(false, N, false, true), 0);
        return true;
    }

    // Build capability from monkey.jungle: sounds everywhere but vivoactive 5/6 (1.2.0).
    (:test)
    function testCapsSounds(logger as Test.Logger) as Boolean {
        logger.debug("Caps.SOUNDS = " + Caps.SOUNDS.toString()
            + ", Caps.CUSTOM_TONES = " + Caps.CUSTOM_TONES.toString()
            + ", Caps.SOUND_DEFAULT_ON = " + Caps.SOUND_DEFAULT_ON.toString());
        Test.assertEqual(WaterLogic.animCues(true, WaterLogic.TONE_CLASSIC, Caps.SOUNDS, false)
            & WaterLogic.CUE_TONE, Caps.SOUNDS ? WaterLogic.CUE_TONE : 0);
        Test.assert(!Caps.CUSTOM_TONES || Caps.SOUNDS);     // melodies only where there are sounds
        Test.assert(!Caps.SOUND_DEFAULT_ON || Caps.SOUNDS); // sounds on by default only with sounds
        return true;
    }

    // Sound of each event (spec 14): animation -> event, list per build, defaults,
    // invalid or unavailable ids -> build default.
    (:test)
    function testTones(logger as Test.Logger) as Boolean {
        Test.assertEqual(WaterLogic.soundEvent(WaterLogic.ANIM_GOAL), WaterLogic.EV_GOAL);
        Test.assertEqual(WaterLogic.soundEvent(WaterLogic.ANIM_BEST), WaterLogic.EV_BEST);
        Test.assertEqual(WaterLogic.soundEvent(WaterLogic.ANIM_MEDAL_SEQ), WaterLogic.EV_MEDAL);
        Test.assertEqual(WaterLogic.soundEvent(WaterLogic.ANIM_MEDAL_VOL), WaterLogic.EV_MEDAL);
        Test.assertEqual(WaterLogic.toneList(false).size(), 4);
        Test.assertEqual(WaterLogic.toneList(true).size(), 8);
        Test.assertEqual(WaterLogic.toneList(true)[0], WaterLogic.TONE_NONE);
        Test.assertEqual(WaterLogic.toneList(true)[4], WaterLogic.TONE_FANFARE);
        // Defaults: Fanfare / Victory / Bell with melodies, Classic without.
        Test.assertEqual(WaterLogic.toneResolve(null, WaterLogic.EV_GOAL, true, true, false), WaterLogic.TONE_FANFARE);
        Test.assertEqual(WaterLogic.toneResolve(null, WaterLogic.EV_BEST, true, true, false), WaterLogic.TONE_VICTORY);
        Test.assertEqual(WaterLogic.toneResolve(null, WaterLogic.EV_MEDAL, true, true, false), WaterLogic.TONE_BELL);
        Test.assertEqual(WaterLogic.toneResolve(null, WaterLogic.EV_GOAL, false, true, false), WaterLogic.TONE_CLASSIC);
        Test.assertEqual(WaterLogic.toneResolve(null, WaterLogic.EV_MEDAL, false, true, false), WaterLogic.TONE_CLASSIC);
        // Stored values: valid kept; invalid or a melody without CUSTOM_TONES -> default.
        Test.assertEqual(WaterLogic.toneResolve(0, WaterLogic.EV_BEST, false, true, false), WaterLogic.TONE_NONE);
        Test.assertEqual(WaterLogic.toneResolve(3, WaterLogic.EV_BEST, false, true, false), WaterLogic.TONE_BIRD);
        Test.assertEqual(WaterLogic.toneResolve(11, WaterLogic.EV_GOAL, true, true, false), WaterLogic.TONE_DROP);
        Test.assertEqual(WaterLogic.toneResolve(11, WaterLogic.EV_GOAL, false, true, false), WaterLogic.TONE_CLASSIC);
        Test.assertEqual(WaterLogic.toneResolve(4, WaterLogic.EV_GOAL, true, true, false), WaterLogic.TONE_FANFARE);
        Test.assertEqual(WaterLogic.toneResolve(-1, WaterLogic.EV_MEDAL, true, true, false), WaterLogic.TONE_BELL);
        Test.assertEqual(WaterLogic.toneResolve("1", WaterLogic.EV_MEDAL, false, true, false), WaterLogic.TONE_CLASSIC);
        Test.assertEqual(WaterLogic.toneResolve(true, WaterLogic.EV_GOAL, false, true, false), WaterLogic.TONE_CLASSIC);
        // Builds whose sounds start off (no sound in 1.1.0): No sound when absent or invalid,
        // a valid stored choice is kept.
        for (var e = WaterLogic.EV_GOAL; e <= WaterLogic.EV_MEDAL; e++) {
            Test.assertEqual(WaterLogic.toneDefault(e, true, false), WaterLogic.TONE_NONE);
            Test.assertEqual(WaterLogic.toneDefault(e, false, false), WaterLogic.TONE_NONE);
            Test.assertEqual(WaterLogic.toneResolve(null, e, true, false, false), WaterLogic.TONE_NONE);
            Test.assertEqual(WaterLogic.toneResolve(99, e, false, false, false), WaterLogic.TONE_NONE);
        }
        Test.assertEqual(WaterLogic.toneResolve(1, WaterLogic.EV_GOAL, false, false, false), WaterLogic.TONE_CLASSIC);
        Test.assertEqual(WaterLogic.toneResolve(11, WaterLogic.EV_GOAL, true, false, false), WaterLogic.TONE_DROP);
        // Old "App sounds" off still stored (migration cut short): absent -> No sound,
        // a stored choice is kept, an invalid one -> the build default.
        Test.assertEqual(WaterLogic.toneResolve(null, WaterLogic.EV_GOAL, true, true, true), WaterLogic.TONE_NONE);
        Test.assertEqual(WaterLogic.toneResolve(3, WaterLogic.EV_GOAL, true, true, true), WaterLogic.TONE_BIRD);
        Test.assertEqual(WaterLogic.toneResolve("x", WaterLogic.EV_GOAL, false, true, true), WaterLogic.TONE_CLASSIC);
        // Store: the build default when absent; setTone writes only real changes.
        Application.Storage.clearValues();
        Store.load();
        var d = WaterLogic.toneDefault(WaterLogic.EV_GOAL, Caps.CUSTOM_TONES, Caps.SOUND_DEFAULT_ON);
        Test.assertEqual(Store.tones[WaterLogic.EV_GOAL], d);
        Test.assertEqual(d == WaterLogic.TONE_NONE, !Caps.SOUND_DEFAULT_ON);   // fresh install
        Store.setTone(WaterLogic.EV_GOAL, d);
        Test.assert(Application.Storage.getValue(Store.K_TONE_GOAL) == null);
        Store.setTone(WaterLogic.EV_BEST, WaterLogic.TONE_ALERT);
        Test.assertEqual(Reminder.readNum(Store.K_TONE_BEST, -1, 100, -9), WaterLogic.TONE_ALERT);
        Store.setTone(WaterLogic.EV_MEDAL, 99);                         // not offered: ignored
        Test.assert(Application.Storage.getValue(Store.K_TONE_MEDAL) == null);
        Store.setTone(WaterLogic.EV_MEDAL, WaterLogic.TONE_BELL);       // only with melodies
        Test.assertEqual(Store.tones[WaterLogic.EV_MEDAL],
            WaterLogic.toneDefault(WaterLogic.EV_MEDAL, Caps.CUSTOM_TONES, Caps.SOUND_DEFAULT_ON));
        Store.load();
        Test.assertEqual(Store.tones[WaterLogic.EV_BEST], WaterLogic.TONE_ALERT);
        Application.Storage.clearValues();
        return true;
    }

    // v6 -> v7: "App sounds" off -> "No sound" for the three events; on -> build default;
    // a sound already chosen is kept; the old key is deleted; idempotent.
    (:test)
    function testMigrationV7(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Test.assertEqual(Store.K_TONE_BEST, Store.K_TONE_GOAL + WaterLogic.EV_BEST);  // key = base + event
        Test.assertEqual(Store.K_TONE_MEDAL, Store.K_TONE_GOAL + WaterLogic.EV_MEDAL);
        Application.Storage.setValue(Store.K_SCHEMA, 6);
        Application.Storage.setValue(Store.K_DAY, today);
        Application.Storage.setValue(Store.K_HIST_DAY, today);
        Application.Storage.setValue(Store.K_TOTAL, 900);
        Application.Storage.setValue(Store.K_SOUNDS, false);
        Store.load();
        Test.assertEqual(Reminder.readNum(Store.K_SCHEMA, 0, 100, -1), 7);
        Test.assert(Application.Storage.getValue(Store.K_SOUNDS) == null);
        for (var e = WaterLogic.EV_GOAL; e <= WaterLogic.EV_MEDAL; e++) {
            Test.assertEqual(Store.tones[e], WaterLogic.TONE_NONE);
            Test.assertEqual(Reminder.readNum(Store.K_TONE_GOAL + e, -1, 100, -9), WaterLogic.TONE_NONE);
        }
        Test.assertEqual(Store.total, 900);
        // Retry after an interrupted run: a sound chosen meanwhile is never overwritten.
        Store.setTone(WaterLogic.EV_BEST, WaterLogic.TONE_BIRD);
        Application.Storage.setValue(Store.K_SCHEMA, 6);
        Application.Storage.setValue(Store.K_SOUNDS, false);
        Store.load();
        Test.assertEqual(Store.tones[WaterLogic.EV_BEST], WaterLogic.TONE_BIRD);
        Test.assertEqual(Store.tones[WaterLogic.EV_GOAL], WaterLogic.TONE_NONE);
        Test.assert(Application.Storage.getValue(Store.K_SOUNDS) == null);
        // Sounds on (or absent): the three keys stay absent -> build default.
        Application.Storage.clearValues();
        Application.Storage.setValue(Store.K_SCHEMA, 6);
        Application.Storage.setValue(Store.K_SOUNDS, true);
        Store.load();
        Test.assert(Application.Storage.getValue(Store.K_SOUNDS) == null);
        for (var e = WaterLogic.EV_GOAL; e <= WaterLogic.EV_MEDAL; e++) {
            Test.assert(Application.Storage.getValue(Store.K_TONE_GOAL + e) == null);
            Test.assertEqual(Store.tones[e], WaterLogic.toneDefault(e, Caps.CUSTOM_TONES, Caps.SOUND_DEFAULT_ON));
        }
        // A melody stored on a build without them shows (and plays) the build default.
        Application.Storage.setValue(Store.K_TONE_GOAL, WaterLogic.TONE_FANFARE);
        Store.load();
        Test.assertEqual(Store.tones[WaterLogic.EV_GOAL],
            Caps.CUSTOM_TONES ? WaterLogic.TONE_FANFARE
                : WaterLogic.toneDefault(WaterLogic.EV_GOAL, false, Caps.SOUND_DEFAULT_ON));
        // ... and is written back as that default (present but invalid -> corrected).
        Test.assertEqual(Reminder.readNum(Store.K_TONE_GOAL, -1, 100, -9), Store.tones[WaterLogic.EV_GOAL]);
        // Present and invalid (wrong type, unknown id) -> the build default is written back;
        // absent keys stay absent (the default is never frozen).
        Application.Storage.setValue(Store.K_TONE_GOAL, "x");
        Application.Storage.setValue(Store.K_TONE_BEST, 99);
        Application.Storage.deleteValue(Store.K_TONE_MEDAL);
        Store.load();
        for (var e = WaterLogic.EV_GOAL; e <= WaterLogic.EV_BEST; e++) {
            var d = WaterLogic.toneDefault(e, Caps.CUSTOM_TONES, Caps.SOUND_DEFAULT_ON);
            Test.assertEqual(Store.tones[e], d);
            Test.assertEqual(Reminder.readNum(Store.K_TONE_GOAL + e, -1, 100, -9), d);
        }
        Test.assert(Application.Storage.getValue(Store.K_TONE_MEDAL) == null);
        // A valid choice is kept untouched.
        Application.Storage.setValue(Store.K_TONE_MEDAL, WaterLogic.TONE_ALERT);
        Store.load();
        Test.assertEqual(Store.tones[WaterLogic.EV_MEDAL], WaterLogic.TONE_ALERT);
        // Migration cut short with "App sounds" off still stored: absent keys mean No sound.
        Application.Storage.clearValues();
        Application.Storage.setValue(Store.K_SCHEMA, 7);
        Application.Storage.setValue(Store.K_SOUNDS, false);
        Application.Storage.setValue(Store.K_TONE_BEST, WaterLogic.TONE_BIRD);
        Store.load();
        Test.assertEqual(Store.tones[WaterLogic.EV_GOAL], WaterLogic.TONE_NONE);
        Test.assertEqual(Store.tones[WaterLogic.EV_BEST], WaterLogic.TONE_BIRD);
        Test.assertEqual(Store.tones[WaterLogic.EV_MEDAL], WaterLogic.TONE_NONE);
        Test.assert(Application.Storage.getValue(Store.K_TONE_GOAL) == null);
        Application.Storage.clearValues();
        return true;
    }

    (:test)
    function testShouldRemind(logger as Test.Logger) as Boolean {
        var now = 1000000;
        var iv = 3600;
        var im = 60;
        var R = Reminder.DECIDE_REMIND;
        var N = Reminder.DECIDE_NONE;
        // nowMin, start, end, total, goal, nowSec, lastLog, lastRemind, interval,
        // held (DND / sleep / off wrist / workout), pace (off here), evening summary already shown (no)
        Test.assertEqual(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, -1, -1, im, false, false, false), R);
        Test.assertEqual(Reminder.shouldRemind(479, 480, 1320, 1000, 2500, now, -1, -1, im, false, false, false), N);  // before window
        Test.assertEqual(Reminder.shouldRemind(1321, 480, 1320, 1000, 2500, now, -1, -1, im, false, false, false), N); // after window
        Test.assertEqual(Reminder.shouldRemind(1320, 480, 1320, 1000, 2500, now, -1, -1, im, false, false, false), Reminder.DECIDE_NIGHT); // end inclusive (evening window)
        Test.assertEqual(Reminder.shouldRemind(600, 480, 1320, 2500, 2500, now, -1, -1, im, false, false, false), N);  // goal met
        Test.assertEqual(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, -1, -1, im, true, false, false), N);   // held
        Test.assertEqual(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, now - 600, -1, im, false, false, false), N); // drank 10 min ago
        Test.assertEqual(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, now - iv, -1, im, false, false, false), R);  // one interval ago
        Test.assertEqual(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, now + 500, -1, im, false, false, false), R); // clock moved back
        Test.assertEqual(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, -1, now - 60, im, false, false, false), N);  // duplicate event
        Test.assertEqual(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, -1, now - iv + 60, im, false, false, false), R); // slightly early
        Test.assert(Reminder.isValidInterval(90) && !Reminder.isValidInterval(50));
        Test.assert(Reminder.isValidTime(1410) && !Reminder.isValidTime(1415) && !Reminder.isValidTime(1440));
        return true;
    }

    // 0.6.0: pace, evening summary, sleep and the order of the 9 steps.
    (:test)
    function testPaceAndNight(logger as Test.Logger) as Boolean {
        // Pace: 8:00-22:00 (840 min), goal 2800.
        Test.assertEqual(Reminder.paceTarget(2800, 480, 480, 1320), 0);
        Test.assertEqual(Reminder.paceTarget(2800, 900, 480, 1320), 1400);   // 15:00: half
        Test.assertEqual(Reminder.paceTarget(2800, 1400, 480, 1320), 2800);  // after the end
        Test.assertEqual(Reminder.paceTarget(2800, 300, 480, 1320), 0);      // before the start
        // tol = 2800 x 60 / 1680 = 100: behind only below 1300 at 15:00.
        Test.assert(Reminder.isBehind(1299, 2800, 900, 480, 1320, 60));
        Test.assert(!Reminder.isBehind(1300, 2800, 900, 480, 1320, 60));
        Test.assert(!Reminder.isBehind(0, 2800, 480, 480, 1320, 60));        // window just started
        // Evening window [F - max(60, I), F], limited by the start.
        Test.assert(Reminder.inNight(1260, 480, 1320, 60));
        Test.assert(!Reminder.inNight(1259, 480, 1320, 60));
        Test.assert(Reminder.inNight(1140, 480, 1320, 180));                 // 3 h interval: from 19:00
        Test.assert(!Reminder.inNight(1139, 480, 1320, 180));
        Test.assert(Reminder.inNight(480, 480, 510, 60));                    // short window: from the start
        // Record: ((last goal day = yesterday) ? streak : 0) + 1 > best, and >= 2.
        Test.assertEqual(Reminder.nightRecord(100, 7, 99, 7), 8);
        Test.assertEqual(Reminder.nightRecord(100, 6, 99, 7), 0);            // only ties
        Test.assertEqual(Reminder.nightRecord(100, 7, 97, 7), 0);            // streak broken
        Test.assertEqual(Reminder.nightRecord(100, 0, -1, 0), 0);            // first day: no "record"
        Test.assertEqual(Reminder.nightRecord(100, 1, 99, 1), 2);
        // Sleep, across midnight and not.
        Test.assert(Reminder.inSleep(23 * 3600, 22 * 3600, 6 * 3600));
        Test.assert(Reminder.inSleep(3600, 22 * 3600, 6 * 3600));
        Test.assert(!Reminder.inSleep(6 * 3600, 22 * 3600, 6 * 3600));
        Test.assert(!Reminder.inSleep(12 * 3600, 22 * 3600, 6 * 3600));
        Test.assert(Reminder.inSleep(14 * 3600, 13 * 3600, 15 * 3600));
        Test.assert(!Reminder.inSleep(14 * 3600, 0, 0));
        // Decision order. 21:30, total 2000 of 2500 (ahead of pace), logged 5 min ago.
        var now = 1000000;
        var im = 60;
        var Nt = Reminder.DECIDE_NIGHT;
        var R = Reminder.DECIDE_REMIND;
        var N = Reminder.DECIDE_NONE;
        // Evening summary ignores pace and "logged recently"...
        Test.assertEqual(Reminder.shouldRemind(1290, 480, 1320, 2000, 2500, now, now - 300, now - 60, im, false, true, false), Nt);
        // ...but not DND / sleep / off wrist / workout (held) or the goal met; once a day.
        Test.assertEqual(Reminder.shouldRemind(1290, 480, 1320, 2000, 2500, now, -1, -1, im, true, true, false), N);
        Test.assertEqual(Reminder.shouldRemind(1290, 480, 1320, 2500, 2500, now, -1, -1, im, false, true, false), N);
        // After the evening summary nothing else that day (decision 1).
        Test.assertEqual(Reminder.shouldRemind(1290, 480, 1320, 1000, 2500, now, -1, -1, im, false, true, true), N);
        Test.assertEqual(Reminder.shouldRemind(900, 480, 1320, 1000, 2800, now, -1, -1, im, false, true, true), N);
        // Pace on: ahead -> nothing; behind -> reminder; off -> reminder.
        Test.assertEqual(Reminder.shouldRemind(900, 480, 1320, 1400, 2800, now, -1, -1, im, false, true, false), N);
        Test.assertEqual(Reminder.shouldRemind(900, 480, 1320, 1000, 2800, now, -1, -1, im, false, true, false), R);
        Test.assertEqual(Reminder.shouldRemind(900, 480, 1320, 1400, 2800, now, -1, -1, im, false, false, false), R);
        // Behind but logged recently -> nothing (step 7 after step 6).
        Test.assertEqual(Reminder.shouldRemind(900, 480, 1320, 1000, 2800, now, now - 60, -1, im, false, true, false), N);
        // Amount left in oz is rounded up.
        Test.assertEqual(Reminder.volLeft(750, true), 26);
        Test.assertEqual(Reminder.volLeft(750, false), 750);
        return true;
    }

    // 1.3.0 "On wrist only": off the wrist is step 3 (held, with DND / sleep; testShouldRemind
    // and testPaceAndNight). Pure judgement of one history sample, newest first:
    // 1 = HR seen, 0 = not seen, -1 = invalid (look at the next one).
    (:test)
    function testWrist(logger as Test.Logger) as Boolean {
        var a = Wrist.AGE_S;
        Test.assertEqual(Wrist.judge(65, 300, a, true), 1);          // recent sample
        Test.assertEqual(Wrist.judge(65, 600, a, true), 1);          // 10 min: still on
        Test.assertEqual(Wrist.judge(65, 601, a, true), 0);          // old sample: off
        Test.assertEqual(Wrist.judge(255, 60, a, true), -1);         // invalid: off with 1 sample
        Test.assertEqual(Wrist.judge(0, 60, a, true), -1);           // zero = no HR
        Test.assertEqual(Wrist.judge(65, -120, a, true), 1);         // clock moved back: recent
        Test.assertEqual(Wrist.judge(null, 0, a, true), 1);          // no sample at all: doubt -> on (audit M1)
        Test.assertEqual(Wrist.judge(null, 0, a, false), 0);         // end after invalid ones: off
        // App warning: any valid sample in the last 2 h counts.
        Test.assertEqual(Wrist.judge(70, 7200, 7200, false), 1);
        Test.assertEqual(Wrist.judge(70, 7201, 7200, false), 0);
        Test.assertEqual(Reminder.K_WRIST, 47);
        return true;
    }

    // Glance "next reminder": first registration + k x I >= max(now, last + I, log + I, start).
    (:test)
    function testNextRemind(logger as Test.Logger) as Boolean {
        var day0 = 1000000 * 60;                 // some local midnight (epoch s)
        var reg = day0 + 8 * 3600 + 600;         // registered at 8:10
        // 9:00 now, hourly: next fire at 9:10
        Test.assertEqual(nr(day0 + 9 * 3600, day0, reg, -1, -1, false), 550);
        // logged at 9:00 -> not before 10:00 -> 10:10
        Test.assertEqual(nr(day0 + 9 * 3600, day0, reg, -1, day0 + 9 * 3600, false), 610);
        // 6:00, registered yesterday at 23:40: first after the 8:00 start = 8:40
        Test.assertEqual(nr(day0 + 6 * 3600, day0, day0 - 1200, -1, -1, false), 520);
        // 21:50 with the next fire at 22:10: past the end -> first one tomorrow (8:10)
        Test.assertEqual(nr(day0 + 21 * 3600 + 3000, day0, reg, -1, -1, false), 1440 + 490);
        // Pace mode skips the start itself: aligned at 8:00 -> 9:00 (decision 2)
        var reg8 = day0 + 8 * 3600;
        Test.assertEqual(nr(day0 + 6 * 3600, day0, reg8, -1, -1, false), 480);
        Test.assertEqual(nr(day0 + 6 * 3600, day0, reg8, -1, -1, true), 540);
        Test.assertEqual(nr(day0 + 22 * 3600 + 600, day0, reg8, -1, -1, true), 1440 + 540);
        // unknown registration: the base itself
        Test.assertEqual(nr(day0 + 9 * 3600, day0, -1, -1, -1, false), 540);
        // a last reminder in the future (clock moved back) does not push it
        Test.assertEqual(nr(day0 + 9 * 3600, day0, -1, day0 + 12 * 3600, -1, false), 540);
        Test.assertEqual(GlanceFmt.clock(840, true, ""), "14:00");
        Test.assertEqual(GlanceFmt.clock(1350, false, "PM"), "10:30 PM");
        Test.assertEqual(GlanceFmt.clock(5, false, "AM"), "12:05 AM");
        return true;
    }

    // 0.6.0: milestones, record proximity, statistics, dates.
    (:test)
    function testMilestonesAndStats(logger as Test.Logger) as Boolean {
        var G = WaterLogic.ANIM_GOAL;
        var B = WaterLogic.ANIM_BEST;
        var MS = WaterLogic.ANIM_MEDAL_SEQ;
        var MV = WaterLogic.ANIM_MEDAL_VOL;
        Test.assertEqual(WaterLogic.medalBits(6, 99999), 0);
        Test.assertEqual(WaterLogic.medalBits(7, 0), 1);
        Test.assertEqual(WaterLogic.medalBits(365, 100000), 31);
        Test.assertEqual(WaterLogic.medalDays(3), 30);
        Test.assertEqual(WaterLogic.medalDays(0), 0);
        // A streak milestone replaces the record; the volume one may come alone.
        Test.assertEqual(WaterLogic.animFlags(true, false, 6, 7, 1), G | MS);
        Test.assertEqual(WaterLogic.animFlags(false, false, 6, 6, WaterLogic.MEDAL_VOL), MV);
        Test.assertEqual(WaterLogic.animFlags(true, false, 8, 9, WaterLogic.MEDAL_VOL), G | B | MV);
        Test.assertEqual(WaterLogic.nextAnim(G | MS | MV), G);
        Test.assertEqual(WaterLogic.nextAnim(MS | MV), MS);
        Test.assertEqual(WaterLogic.nextAnim(B | MV), B);
        Test.assertEqual(WaterLogic.nextAnim(MV), MV);
        // Close to the record (spec 08 examples).
        Test.assertEqual(WaterLogic.nearRecord(10, 8, false), 3);
        Test.assertEqual(WaterLogic.nearRecord(10, 10, false), 1);
        Test.assertEqual(WaterLogic.nearRecord(10, 10, true), 0);
        Test.assertEqual(WaterLogic.nearRecord(10, 6, false), 0);
        Test.assertEqual(WaterLogic.nearRecord(1, 1, false), 0);
        Test.assertEqual(WaterLogic.nearRecord(10, 0, false), 0);
        // Statistics.
        var ml = WaterLogic.cleanHistory(null, WaterLogic.TOTAL_MAX);
        Test.assertEqual(WaterLogic.avg7(ml), -1);
        ml[29] = 2000;
        ml[28] = 1000;
        ml[22] = 3000;                           // 8 days ago: outside the 7
        Test.assertEqual(WaterLogic.avg7(ml), 1500);
        var pct = WaterLogic.cleanHistory(null, WaterLogic.PCT_MAX);
        pct[29] = 120;
        pct[28] = 50;
        pct[0] = 100;                            // 30 days ago: outside
        var gd = WaterLogic.goalDays(pct, 40);
        Test.assertEqual(gd[0], 1);
        Test.assertEqual(gd[1], 2);              // open day not counted
        gd = WaterLogic.goalDays(pct, 100);
        Test.assertEqual(gd[0], 2);
        Test.assertEqual(gd[1], 3);
        // Dates.
        var d = WaterLogic.dateOf(WaterLogic.dayNumber(2026, 12, 9));
        Test.assertEqual(d[0], 2026);
        Test.assertEqual(d[1], 12);
        Test.assertEqual(d[2], 9);
        d = WaterLogic.dateOf(WaterLogic.dayNumber(2028, 2, 29));
        Test.assertEqual(d[1], 2);
        Test.assertEqual(d[2], 29);
        d = WaterLogic.dateOf(0);
        Test.assertEqual(d[0], 1970);
        Test.assertEqual(Reminder.weekday(0), 4);                                  // Thursday
        Test.assertEqual(Reminder.weekday(WaterLogic.dayNumber(2026, 12, 6)), 0);  // Sunday
        // Evening summary button is a valid action.
        Test.assert(WaterLogic.actionId([Reminder.ACTION_NIGHT, 100, 5, 500], 100, -1) != null);
        Test.assert(WaterLogic.actionId([9, 100, 5, 500], 100, -1) == null);
        return true;
    }

    // v4 -> v5: 7-day history kept as the last days, milestones from the best streak,
    // nothing lost; rollover counts lifetime / best day once; milestones never clear.
    (:test)
    function testMigrationV4AndRollover(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_SCHEMA, 4);
        Application.Storage.setValue(Store.K_DAY, today - 1);
        Application.Storage.setValue(Store.K_TOTAL, 3000);
        Application.Storage.setValue(Store.K_GOAL, 2500);
        Application.Storage.setValue(Store.K_BEST, 31);
        Application.Storage.setValue(Store.K_STREAK, 5);
        Application.Storage.setValue(Store.K_LAST_GOAL_DAY, today - 1);
        Application.Storage.setValue(Store.K_HISTORY, [10, 20, 30, 40, 50, 60, 100]);
        Application.Storage.setValue(Store.K_HIST_DAY, today - 1);
        Store.load();
        Test.assertEqual(Reminder.readNum(Store.K_SCHEMA, -100, 100000, -99), Store.SCHEMA_VERSION);
        Test.assertEqual(Store.history.size(), 30);
        Test.assertEqual(Store.history[0], WaterLogic.HIST_NONE);
        Test.assertEqual(Store.history[22], 10);             // old days kept, shifted by the roll
        Test.assertEqual(Store.history[28], 100);
        Test.assertEqual(Store.history[29], 120);            // yesterday 3000 / 2500
        Test.assertEqual(Store.histMl[28], WaterLogic.HIST_NONE); // migrated: ml unknown
        Test.assertEqual(Store.histMl[29], 3000);
        Test.assertEqual(Store.medals, 3);                   // 7 and 30 days from the best streak
        Test.assertEqual(Store.lifetime, 3000);
        Test.assertEqual(Store.bestDayMl, 3000);
        Test.assertEqual(Store.bestDay, today - 1);
        Test.assertEqual(Store.streak, 5);
        // Loading again (same day) changes nothing: idempotent.
        Store.load();
        Test.assertEqual(Store.lifetime, 3000);
        Test.assertEqual(Store.history[29], 120);
        // 100 L: lit on the addition that crosses it, animated, never cleared by undo.
        Application.Storage.setValue(Store.K_LIFETIME, 99000);
        Store.load();
        Store.addWater(500);
        Test.assertEqual(Store.lastAnim & WaterLogic.ANIM_MEDAL_VOL, 0);
        Store.addWater(600);
        Test.assert((Store.lastAnim & WaterLogic.ANIM_MEDAL_VOL) != 0);
        Test.assert((Store.medals & WaterLogic.MEDAL_VOL) != 0);
        Store.undoLast();
        Test.assert((Store.medals & WaterLogic.MEDAL_VOL) != 0);
        Store.load();
        Test.assert((Store.medals & WaterLogic.MEDAL_VOL) != 0);
        Test.assert(Store.pace);                             // pace absent = on
        Store.setPace(false);
        Test.assert(!Reminder.readBool(Reminder.K_PACE, true));
        Application.Storage.clearValues();
        return true;
    }

    (:test)
    function testSharedKeys(logger as Test.Logger) as Boolean {
        Test.assertEqual(Store.K_TOTAL, Reminder.K_TOTAL);
        Test.assertEqual(Store.K_DAY, Reminder.K_DAY);
        Test.assertEqual(Store.K_GOAL, Reminder.K_GOAL);
        Test.assertEqual(Store.K_BOTTLE, Reminder.K_BOTTLE);
        Test.assertEqual(Store.K_STREAK, 5);
        Test.assertEqual(Store.K_BEST, 6);
        Test.assertEqual(Store.K_LAST_GOAL_DAY, 7);
        return true;
    }

    // v1 storage (Etapa 1) -> v3: everything preserved, new keys with safe defaults.
    (:test)
    function testMigrationV1(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_SCHEMA, 1);
        Application.Storage.setValue(Store.K_TOTAL, 1800);
        Application.Storage.setValue(Store.K_DAY, today);
        Application.Storage.setValue(Store.K_GOAL, 3000);
        Application.Storage.setValue(Store.K_WEIGHT, 82);
        Application.Storage.setValue(Store.K_STREAK, 4);
        Application.Storage.setValue(Store.K_BEST, 9);
        Application.Storage.setValue(Store.K_LAST_GOAL_DAY, today - 1);
        Application.Storage.setValue(Store.K_VIBRATION, false);
        Store.load();
        Test.assertEqual(Reminder.readNum(Store.K_SCHEMA, -100, 100000, -99), Store.SCHEMA_VERSION);
        Test.assertEqual(Store.total, 1800);
        Test.assertEqual(Store.goal, 3000);
        Test.assertEqual(Store.weight, 820);
        Test.assertEqual(Store.streak, 4);
        Test.assertEqual(Store.best, 9);
        Test.assertEqual(Store.lastGoalDay, today - 1);
        Test.assert(!Store.vibration);
        Test.assert(Store.notifOn);
        Test.assertEqual(Store.notifMode, Reminder.MODE_STD);
        Test.assertEqual(Store.notifStart, 480);
        Test.assertEqual(Store.notifEnd, 1320);
        Test.assertEqual(Store.notifInterval, 60);
        for (var e = WaterLogic.EV_GOAL; e <= WaterLogic.EV_MEDAL; e++) {
            Test.assertEqual(Store.tones[e], WaterLogic.toneDefault(e, Caps.CUSTOM_TONES, Caps.SOUND_DEFAULT_ON));
        }
        Test.assertEqual(Store.goalAnimDay, -1);
        Test.assert(Reminder.readBool(Reminder.K_NOTIF_ON, false));
        // Running the migration again changes nothing.
        Application.Storage.setValue(Reminder.K_NOTIF_INTERVAL, 90);
        Store.load();
        Test.assertEqual(Reminder.readNum(Reminder.K_NOTIF_INTERVAL, -100, 100000, -99), 90);
        Test.assertEqual(Store.total, 1800);
        Application.Storage.clearValues();
        return true;
    }

    // Invalid values fall back to the field default without touching the others.
    (:test)
    function testInvalidValues(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        Application.Storage.setValue(Store.K_SCHEMA, 3);
        Application.Storage.setValue(Store.K_GOAL, "x");
        Application.Storage.setValue(Store.K_WEIGHT, 750);
        Application.Storage.setValue(Store.K_BOTTLE, 99999);
        Application.Storage.setValue(Store.K_UNDO, [100, 200]);
        Application.Storage.setValue(Reminder.K_NOTIF_START, 1300);
        Application.Storage.setValue(Reminder.K_NOTIF_END, 1290);   // end before start -> default window
        Application.Storage.setValue(Reminder.K_NOTIF_INTERVAL, 50);
        Store.load();
        Test.assertEqual(Store.goal, 2500);
        Test.assertEqual(Store.weight, 750);
        Test.assertEqual(Store.bottle, 500);
        Test.assertEqual(peek(), 0);       // no total today: nothing to undo
        Test.assertEqual(Store.notifStart, 480);
        Test.assertEqual(Store.notifEnd, 1320);
        Test.assertEqual(Store.notifInterval, 60);
        Application.Storage.clearValues();
        return true;
    }

    // Audit M1: a stored day / last goal day in the future must not freeze the day.
    (:test)
    function testFutureDates(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_SCHEMA, 3);
        Application.Storage.setValue(Store.K_DAY, today + 400);
        Application.Storage.setValue(Store.K_TOTAL, 2500);
        Application.Storage.setValue(Store.K_STREAK, 7);
        Application.Storage.setValue(Store.K_BEST, 7);
        Application.Storage.setValue(Store.K_LAST_GOAL_DAY, today + 400);
        Store.load();
        Test.assertEqual(Store.day, today);
        Test.assertEqual(Store.total, 0);                 // day reset, water can be added again
        Test.assertEqual(Store.currentStreak(), 0);       // streak broken
        Test.assertEqual(Store.best, 7);                  // best kept
        Test.assertEqual(Reminder.readNum(Store.K_DAY, 0, 0x7FFFFFFF, -1), today);
        // Time zone moved back 1 day: total kept.
        Application.Storage.setValue(Store.K_DAY, today + 1);
        Application.Storage.setValue(Store.K_TOTAL, 900);
        Store.load();
        Test.assertEqual(Store.total, 900);
        Application.Storage.clearValues();
        return true;
    }

    // No cap, animations once per day, undo stack, streak follows the undo.
    (:test)
    function testStoreAddUndo(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_GOAL, 1000);
        Application.Storage.setValue(Store.K_STREAK, 2);
        Application.Storage.setValue(Store.K_BEST, 2);
        Application.Storage.setValue(Store.K_LAST_GOAL_DAY, today - 1);
        Store.load();
        Test.assert(!Store.tipSeen);
        Test.assertEqual(Store.addWater(750), 750);
        Test.assert(Store.tipSeen);                              // first addition retires the tip
        Test.assertEqual(Store.lastAnim, 0);
        Test.assertEqual(Store.addWater(750), 750);              // whole value, past the goal
        Test.assert(Store.lastCrossed);
        Test.assertEqual(Store.lastAnim, WaterLogic.ANIM_GOAL | WaterLogic.ANIM_BEST); // 3 > 2
        Test.assertEqual(Store.total, 1500);
        Test.assertEqual(WaterLogic.percent(Store.total, Store.goal), 150);
        Test.assertEqual(Store.currentStreak(), 3);
        Test.assertEqual(Store.addWater(500), 500);              // after the goal: no animation
        Test.assertEqual(Store.lastAnim, 0);
        // Undo: LIFO, persisted.
        Test.assertEqual(peek(), 500);
        Test.assertEqual(Store.undoLast(), 500);
        Test.assertEqual(Store.total, 1500);
        Test.assertEqual(Store.currentStreak(), 3);              // still above the goal
        Test.assertEqual(Store.undoLast(), 750);                 // below the goal again
        Test.assertEqual(Store.total, 750);
        Test.assertEqual(Store.currentStreak(), 2);              // streak back
        Test.assertEqual(Store.best, 2);
        Test.assertEqual((Application.Storage.getValue(Store.K_LOG) as Array).size(), 1);
        // Crossing again: streak counted again, no second celebration today.
        Test.assertEqual(Store.addWater(300), 300);
        Test.assert(Store.lastCrossed);
        Test.assertEqual(Store.lastAnim, 0);
        Test.assertEqual(Store.currentStreak(), 3);
        // Reset today empties the stack.
        Store.resetToday();
        Test.assertEqual(peek(), 0);
        Test.assertEqual(Store.undoLast(), 0);
        Test.assertEqual(Store.total, 0);
        // Day rollover empties the stack.
        Store.addWater(200);
        Application.Storage.setValue(Store.K_DAY, today - 1);
        Store.load();
        Test.assertEqual(Store.total, 0);
        Test.assertEqual(peek(), 0);
        Application.Storage.clearValues();
        return true;
    }

    // v2 storage (Etapa 2) -> v3: everything kept, weight kg -> tenths of kg.
    (:test)
    function testMigrationV2(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_SCHEMA, 2);
        Application.Storage.setValue(Store.K_TOTAL, 2100);
        Application.Storage.setValue(Store.K_DAY, today);
        Application.Storage.setValue(Store.K_GOAL, 2800);
        Application.Storage.setValue(Store.K_WEIGHT, 82);
        Application.Storage.setValue(Store.K_STREAK, 6);
        Application.Storage.setValue(Store.K_BEST, 11);
        Application.Storage.setValue(Store.K_LAST_GOAL_DAY, today - 1);
        Application.Storage.setValue(Store.K_VIBRATION, false);
        Application.Storage.setValue(Store.K_PREV_STREAK, 5);
        Application.Storage.setValue(Store.K_PREV_LAST, today - 2);
        Application.Storage.setValue(Store.K_PREV_BEST, 11);
        Application.Storage.setValue(Store.K_GOAL_ANIM_DAY, today - 1);
        Application.Storage.setValue(Store.K_SOUNDS, false);
        Application.Storage.setValue(Reminder.K_NOTIF_ON, false);
        Application.Storage.setValue(Reminder.K_NOTIF_MODE, Reminder.MODE_CUSTOM);
        Application.Storage.setValue(Reminder.K_NOTIF_START, 540);
        Application.Storage.setValue(Reminder.K_NOTIF_END, 1200);
        Application.Storage.setValue(Reminder.K_NOTIF_INTERVAL, 90);
        Application.Storage.setValue(Reminder.K_LAST_LOG, 123456);
        Application.Storage.setValue(Reminder.K_LAST_REMIND, 123999);
        Store.load();
        Test.assertEqual(Reminder.readNum(Store.K_SCHEMA, -100, 100000, -99), Store.SCHEMA_VERSION);
        Test.assertEqual(Store.total, 2100);
        Test.assertEqual(Store.goal, 2800);
        Test.assertEqual(Store.weight, 820);
        Test.assert(Store.weightSaved);
        Test.assertEqual(Store.streak, 6);
        Test.assertEqual(Store.best, 11);
        Test.assertEqual(Store.lastGoalDay, today - 1);
        Test.assertEqual(Store.currentStreak(), 6);
        Test.assert(!Store.vibration);
        Test.assertEqual(Store.prevStreak, 5);
        Test.assertEqual(Store.prevLast, today - 2);
        Test.assertEqual(Store.prevBest, 11);
        Test.assertEqual(Store.goalAnimDay, today - 1);
        Test.assertEqual(Store.tones[WaterLogic.EV_GOAL], WaterLogic.TONE_NONE);  // sounds off (v7)
        Test.assertEqual(Store.tones[WaterLogic.EV_MEDAL], WaterLogic.TONE_NONE);
        Test.assert(!Store.notifOn);
        Test.assertEqual(Store.notifMode, Reminder.MODE_CUSTOM);
        Test.assertEqual(Store.notifStart, 540);
        Test.assertEqual(Store.notifEnd, 1200);
        Test.assertEqual(Store.notifInterval, 90);
        Test.assertEqual(Reminder.readNum(Reminder.K_LAST_LOG, 0, 0x7FFFFFFF, -1), 123456);
        Test.assertEqual(Reminder.readNum(Reminder.K_LAST_REMIND, 0, 0x7FFFFFFF, -1), 123999);
        // New keys with safe defaults.
        Test.assertEqual(Store.bottle, 500);
        Test.assert(!Store.tipSeen);
        Test.assertEqual(peek(), 0);
        Test.assertEqual(Store.lastAction, -1);
        // Running again (or after an interrupted run) never converts twice.
        Application.Storage.setValue(Store.K_SCHEMA, 2);
        Store.load();
        Test.assertEqual(Store.weight, 820);
        Test.assertEqual(Store.total, 2100);
        Application.Storage.clearValues();
        return true;
    }

    (:test)
    function testUnits(logger as Test.Logger) as Boolean {
        Test.assertEqual(Reminder.mlToOz(500), 17);
        Test.assertEqual(Reminder.mlToOz(2500), 85);
        Test.assertEqual(Reminder.ozToMl(16), 473);
        Test.assertEqual(Reminder.ozToMl(8), 237);
        Test.assertEqual(WaterLogic.lbToDkg(154), 699);
        Test.assertEqual(WaterLogic.dkgToLb(700), 154);
        Test.assertEqual(WaterLogic.dkgToLb(300), 66);
        Test.assertEqual(WaterLogic.lbToDkg(67), 304);             // inside 30-200 kg
        Test.assertEqual(WaterLogic.lbToDkg(440), 1996);
        Test.assertEqual(WaterLogic.dkgToKg(825), 83);
        Test.assertEqual(WaterLogic.snap(473, 100, 1500, 50), 450);
        Test.assertEqual(WaterLogic.snap(5, 100, 1500, 50), 100);
        Test.assertEqual(Reminder.volNum(500, true), 17);
        Test.assertEqual(Reminder.volNum(500, false), 500);
        return true;
    }

    (:test)
    function testGlanceFormat(logger as Test.Logger) as Boolean {
        Test.assertEqual(GlanceFmt.liters(1250, 2500, ","), "1,2 / 2,5");
        Test.assertEqual(GlanceFmt.liters(1299, 2450, "."), "1.2 / 2.5");   // goal rounded, total down
        Test.assertEqual(GlanceFmt.liters(2460, 2450, ","), "2,5 / 2,5");   // met: at least the goal
        Test.assertEqual(GlanceFmt.liters(2440, 2450, ","), "2,4 / 2,5");   // not met: never looks met
        Test.assertEqual(GlanceFmt.liters(3500, 2500, ","), "3,5 / 2,5");   // no ceiling
        Test.assertEqual(GlanceFmt.liters(0, 6000, ","), "0,0 / 6,0");
        Test.assertEqual(GlanceFmt.oz(1250, 2500), "42 / 85");
        Test.assertEqual(GlanceFmt.oz(2500, 2500), "85 / 85");
        return true;
    }

    (:test)
    function testMidnightAndAction(logger as Test.Logger) as Boolean {
        Test.assertEqual(WaterLogic.msToMidnight(0), 86402000);
        Test.assertEqual(WaterLogic.msToMidnight(86399), 3000);
        Test.assertEqual(WaterLogic.msToMidnight(23 * 3600), 3602000);
        var A = Reminder.ACTION_ADD;
        var r = WaterLogic.actionId([A, 100, 5000, 500], 100, -1);
        Test.assert(r != null);
        Test.assertEqual((r as [Number, Number])[0], 5000);
        Test.assertEqual((r as [Number, Number])[1], 500);
        Test.assert(WaterLogic.actionId([A, 100, 5000, 500], 100, 5000) == null);  // already used
        Test.assert(WaterLogic.actionId([A, 100, 4000, 500], 100, 5000) == null);  // older one (M3)
        Test.assert(WaterLogic.actionId([A, 99, 5000, 500], 100, -1) == null);     // tapped after midnight
        Test.assert(WaterLogic.actionId([Reminder.ACTION_POST, 100, 6000, 750], 100, 5000) != null);
        Test.assert(WaterLogic.actionId([7, 100, 5000, 500], 100, -1) == null);
        Test.assert(WaterLogic.actionId([A, 100, 5000, 40], 100, -1) == null);     // ml out of range
        Test.assert(WaterLogic.actionId([A, 100, 5000, 50], 100, -1) != null);     // small cup minimum
        Test.assert(WaterLogic.actionId([A, 100, 5000, 9000], 100, -1) == null);
        Test.assert(WaterLogic.actionId([A, 100, 5000], 100, -1) == null);         // old 3-item payload
        Test.assert(WaterLogic.actionId(0, 100, -1) == null);                      // body tap
        Test.assert(WaterLogic.actionId(null, 100, -1) == null);
        Test.assert(WaterLogic.actionId([A, "x", 5000, 500], 100, -1) == null);
        // Store: adds the bottle once.
        Application.Storage.clearValues();
        Application.Storage.setValue(Store.K_BOTTLE, 750);
        Store.load();
        // The button's ml win over the current bottle (bottle changed after the reminder).
        var data = [A, Store.today(), 4242, 500];
        Test.assertEqual(Store.takeAction(data), 500);
        Test.assertEqual(Store.takeAction(data), 0);
        Test.assertEqual(Store.total, 500);
        Test.assertEqual(Reminder.readNum(Store.K_LAST_ACTION, 0, 0x7FFFFFFF, -1), 4242);
        Application.Storage.clearValues();
        return true;
    }

    // ---- Etapa 4 ----

    (:test)
    function testHistoryRoll(logger as Test.Logger) as Boolean {
        var N = WaterLogic.HIST_NONE;
        var P = WaterLogic.PCT_MAX;
        var h = WaterLogic.cleanHistory([10, 20, 30, 40, 50, 60, 70], P);   // v4 (7 days) padded
        Test.assertEqual(h.size(), 30);
        Test.assertEqual(h[22], N);
        Test.assertEqual(h[23], 10);
        Test.assertEqual(h[29], 70);
        var r = WaterLogic.rollHistory(h, 100, 140, 101, P);      // next day
        Test.assertEqual(r.size(), 30);
        Test.assertEqual(r[22], 10);
        Test.assertEqual(r[29], 140);
        r = WaterLogic.rollHistory(h, 100, 80, 103, P);           // 2 days not opened -> 0
        Test.assertEqual(r[27], 80);
        Test.assertEqual(r[28], 0);
        Test.assertEqual(r[29], 0);
        Test.assertEqual(r[26], 70);
        r = WaterLogic.rollHistory(h, 100, 80, 200, P);           // long absence
        Test.assertEqual(r[0], 0);
        Test.assertEqual(r[29], 0);
        r = WaterLogic.rollHistory(h, 100, 2000, 130, P);         // pct clamped; 30-day gap: old day at [0]
        Test.assertEqual(r[0], 999);
        r = WaterLogic.rollHistory(h, -1, 50, 101, P);            // unknown day: no data
        Test.assertEqual(r[29], N);
        r = WaterLogic.rollHistory(h, 400, 50, 101, P);           // invalid future day
        Test.assertEqual(r[0], N);
        r = WaterLogic.rollHistory(h, 100, 150000, 101, WaterLogic.TOTAL_MAX);   // ml clamped
        Test.assertEqual(r[29], WaterLogic.TOTAL_MAX);
        var c = WaterLogic.cleanHistory([1, "x", -5, 1000, 50, 100, 0], P);
        Test.assertEqual(c[24], N);
        Test.assertEqual(c[25], N);
        Test.assertEqual(c[26], N);
        Test.assertEqual(c[27], 50);
        Test.assertEqual(WaterLogic.cleanHistory([1, 2], P).size(), 30);
        Test.assertEqual(WaterLogic.cleanHistory([1, 2], P)[29], N);
        Test.assertEqual(WaterLogic.cleanHistory(null, P)[0], N);
        return true;
    }

    (:test)
    function testSmartGoal(logger as Test.Logger) as Boolean {
        Test.assertEqual(WaterLogic.smartMl(3600), 500);
        Test.assertEqual(WaterLogic.smartMl(1800), 250);
        Test.assertEqual(WaterLogic.smartMl(600), 100);           // 83 -> 100
        Test.assertEqual(WaterLogic.smartMl(300), 50);            // 42 -> 50
        Test.assertEqual(WaterLogic.smartMl(0), 0);
        Test.assertEqual(WaterLogic.smartMl(5400), 750);
        // Audit B2: absurd durations are limited to 24 h, no overflow.
        Test.assertEqual(WaterLogic.smartMl(0x7FFFFFFF), 12000);
        Test.assertEqual(WaterLogic.smartMl(86400), 12000);
        var dayStart = 100000;
        var now = 200000;
        var acts = [[101000, 3600], [105000, 5400], [99000, 7200]] as Array<[Number, Number]>;
        var p = WaterLogic.smartPlan(acts, dayStart, now, -1, 0);
        Test.assertEqual(p[0], 1250);                              // yesterday ignored
        Test.assertEqual(p[1], 105000);
        var p2 = WaterLogic.smartPlan(acts, dayStart, now, p[1], p[0]);   // never counted twice
        Test.assertEqual(p2[0], 1250);
        Test.assertEqual(p2[1], 105000);
        acts.add([109000, 10800]);                                 // +1500 -> ceiling
        var p3 = WaterLogic.smartPlan(acts, dayStart, now, p[1], p[0]);
        Test.assertEqual(p3[0], 1500);
        Test.assertEqual(p3[1], 109000);
        // One absurd workout + a normal one: ceiling, never negative.
        var bad = [[101000, 0x7FFFFFFF], [102000, 3600]] as Array<[Number, Number]>;
        Test.assertEqual(WaterLogic.smartPlan(bad, dayStart, now, -1, 0)[0], 1500);
        // A start in the future is not counted (audit B3).
        var fut = [[300000, 3600]] as Array<[Number, Number]>;
        Test.assertEqual(WaterLogic.smartPlan(fut, dayStart, now, -1, 0)[1], -1);
        return true;
    }

    // Epoch rule for UserActivity.startTime: nearest to now, not in the future.
    (:test)
    function testWorkoutEpoch(logger as Test.Logger) as Boolean {
        var off = Workouts.GARMIN_EPOCH_OFFSET;
        var now = 1800000000;                                      // 2027
        Test.assertEqual(Workouts.startOf(now - 600, now), now - 600);          // Unix
        Test.assertEqual(Workouts.startOf(now - 600 - off, now), now - 600);    // Garmin epoch
        var now2 = 2100000000;                                     // 2036, after the old 2031 limit
        Test.assertEqual(Workouts.startOf(now2 - 600 - off, now2), now2 - 600);
        Test.assertEqual(Workouts.startOf(now2 - 600, now2), now2 - 600);
        Test.assertEqual(Workouts.startOf(now + 7200, now), -1);               // future: invalid
        Test.assertEqual(Workouts.durOf(200000), 86400);
        return true;
    }

    (:test)
    function testPostWorkoutDecision(logger as Test.Logger) as Boolean {
        Test.assert(Reminder.shouldAskPost(true, 600));
        Test.assert(Reminder.shouldAskPost(true, 3600));
        Test.assert(!Reminder.shouldAskPost(true, 599));           // < 10 min
        Test.assert(Reminder.shouldAskPost(true, -1));             // unknown: ask
        Test.assert(!Reminder.shouldAskPost(false, 3600));         // reminders off
        return true;
    }

    // Smart extra on top of the base goal, background view of it, reset at rollover.
    (:test)
    function testStoreSmartAndHistory(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_SCHEMA, 4);
        Application.Storage.setValue(Store.K_GOAL, 2000);
        Application.Storage.setValue(Store.K_DAY, today);
        Application.Storage.setValue(Store.K_TOTAL, 1900);
        Application.Storage.setValue(Store.K_SMART, true);
        Application.Storage.setValue(Store.K_SMART_EXTRA, 500);
        Store.load();
        Test.assertEqual(Store.goal, 2000);
        Test.assertEqual(Store.dayGoal(), 2500);
        Test.assertEqual(Reminder.goalToday(today), 2500);
        Store.addWater(200);                                       // 2100 < 2500: not met
        Test.assert(!Store.lastCrossed);
        Store.setSmart(false);
        Test.assertEqual(Store.dayGoal(), 2000);
        Test.assertEqual(Reminder.goalToday(today), 2000);
        Store.setSmart(true);
        // Rollover after 3 days closed: history 84%, 0, 0; extra reset; base kept.
        Application.Storage.setValue(Store.K_DAY, today - 3);
        Store.load();
        var h = Store.history;
        Test.assertEqual(h[27], 84);                               // 2100 / 2500
        Test.assertEqual(h[28], 0);
        Test.assertEqual(h[29], 0);
        Test.assertEqual(h[26], WaterLogic.HIST_NONE);
        Test.assertEqual(Store.histMl[27], 2100);
        Test.assertEqual(Store.histMl[28], 0);
        Test.assertEqual(Store.smartExtra, 0);
        Test.assertEqual(Store.goal, 2000);
        Test.assertEqual((Application.Storage.getValue(Store.K_HISTORY) as Array).size(), 30);
        Application.Storage.clearValues();
        return true;
    }

    // v3 storage (Etapa 3) -> v4: everything kept, smart goal off, history empty.
    (:test)
    function testMigrationV3(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_SCHEMA, 3);
        Application.Storage.setValue(Store.K_TOTAL, 1200);
        Application.Storage.setValue(Store.K_DAY, today);
        Application.Storage.setValue(Store.K_GOAL, 3100);
        Application.Storage.setValue(Store.K_WEIGHT, 815);
        Application.Storage.setValue(Store.K_STREAK, 4);
        Application.Storage.setValue(Store.K_BEST, 8);
        Application.Storage.setValue(Store.K_LAST_GOAL_DAY, today - 1);
        Application.Storage.setValue(Store.K_UNDO, [700, 500]);
        Application.Storage.setValue(Store.K_TIP_HOLD, true);
        Application.Storage.setValue(Store.K_BOTTLE, 750);
        Application.Storage.setValue(Store.K_LAST_ACTION, 777);
        Application.Storage.setValue(Reminder.K_NOTIF_INTERVAL, 120);
        Store.load();
        Test.assertEqual(Reminder.readNum(Store.K_SCHEMA, -100, 100000, -99), Store.SCHEMA_VERSION);
        Test.assertEqual(Store.total, 1200);
        Test.assertEqual(Store.goal, 3100);
        Test.assertEqual(Store.weight, 815);                       // no second conversion
        Test.assertEqual(Store.streak, 4);
        Test.assertEqual(Store.best, 8);
        Test.assertEqual(peek(), 500);
        Test.assert(Store.tipSeen);
        Test.assertEqual(Store.bottle, 750);
        Test.assertEqual(Store.lastAction, 777);
        Test.assertEqual(Store.notifInterval, 120);
        Test.assert(!Store.smart);
        Test.assertEqual(Store.dayGoal(), 3100);
        Test.assertEqual(Store.history[0], WaterLogic.HIST_NONE);
        Test.assertEqual(Store.history[29], WaterLogic.HIST_NONE);
        Test.assertEqual(Store.medals, 1);                         // best 8: 7-day milestone, no animation
        Application.Storage.clearValues();
        return true;
    }

    // Audit B2: opening a picker and confirming without a change keeps the stored value.
    (:test)
    function testPickerNoChange(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        Application.Storage.setValue(Store.K_GOAL, 2500);
        Application.Storage.setValue(Store.K_BOTTLE, 500);
        Application.Storage.setValue(Store.K_WEIGHT, 700);
        Store.load();
        Units.init();
        var saved = Units.imp;
        for (var k = 0; k < 2; k++) {
            Units.imp = (k == 1);           // metric, then imperial
            Test.assert(new GoalPickerView(PICK_GOAL).storedValue() == null);
            Test.assert(new GoalPickerView(PICK_BOTTLE).storedValue() == null);
            Test.assert(new GoalPickerView(PICK_START).storedValue() == null);
            Test.assertEqual(new GoalPickerView(PICK_WEIGHT).storedValue() as Number, 700);
            // A real change is saved, converted.
            var v = new GoalPickerView(PICK_GOAL);
            v.adjust(1);
            Test.assertEqual(v.storedValue() as Number, k == 1 ? Reminder.ozToMl(88) : 2600);
        }
        Units.imp = saved;
        Application.Storage.clearValues();
        return true;
    }

    // Runs a sequence of press events from a new cycle; returns how many times it opened.
    // Minutes after day0 of the next reminder, all days active, no pause.
    function nr(now as Number, day0 as Number, reg as Number, last as Number, log as Number,
            pace as Boolean) as Number {
        var n = Reminder.nextRemind(now, day0, 100, [480, 1320, 60], reg, last, log, pace,
            Reminder.DAYS_ALL, -1);
        return (n - day0) / 60;
    }

    // ml of the newest entry of today's log, 0 = none.
    function peek() as Number {
        var e = Store.lastEntry();
        return e >= 0 ? WaterLogic.logMl(e) : 0;
    }

    function opens(evs as Array<Number>) as Number {
        var st = 0;
        var n = 0;
        for (var i = 0; i < evs.size(); i++) {
            st = WaterLogic.pressStep(st, evs[i]);
            if ((st & WaterLogic.PRESS_OPEN) != 0) {
                n++;
                st = WaterLogic.PRESS_DONE;
            }
        }
        return n;
    }

    // Nav B1: a short START opens Add water exactly once, whatever the event order.
    (:test)
    function testStartPressOrder(logger as Test.Logger) as Boolean {
        var S = WaterLogic.PRESS_SEL;
        var R = WaterLogic.PRESS_REL;
        var T = WaterLogic.PRESS_TIMEOUT;
        Test.assertEqual(opens([S, R]), 1);         // onSelect at press time
        Test.assertEqual(opens([R, S]), 1);         // released first
        Test.assertEqual(opens([R, T]), 1);         // onSelect lost: timeout opens
        Test.assertEqual(opens([R, S, T]), 1);      // never twice
        Test.assertEqual(opens([R, T, S]), 1);      // late onSelect after the timeout
        Test.assertEqual(opens([S, R, S, T]), 1);
        Test.assertEqual(opens([S]), 0);            // still held: the hold decides
        Test.assertEqual(opens([S, T]), 0);         // no timeout without a release
        Test.assertEqual(WaterLogic.pressStep(WaterLogic.PRESS_DONE, S), WaterLogic.PRESS_DONE);
        return true;
    }

    // Editing Start / End / Interval in the standard mode switches to Custom.
    (:test)
    function testNotifAutoCustom(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        Store.load();
        Test.assertEqual(Store.notifMode, Reminder.MODE_STD);
        Test.assertEqual(Store.effStart(), Reminder.STD_START);
        Store.setNotifStart(540);
        Test.assertEqual(Store.notifMode, Reminder.MODE_CUSTOM);
        Test.assertEqual(Store.notifStart, 540);
        Test.assertEqual(Store.notifEnd, Reminder.STD_END);
        Test.assertEqual(Store.notifInterval, Reminder.STD_INTERVAL);
        var sch = Reminder.schedule();
        Test.assertEqual(sch[0], 540);
        Store.setNotifMode(Reminder.MODE_STD);
        Store.setNotifInterval(90);
        Test.assertEqual(Store.notifMode, Reminder.MODE_CUSTOM);
        Test.assertEqual(Store.notifStart, Reminder.STD_START);    // from what was shown
        Test.assertEqual(Store.intervalMin(), 90);
        Application.Storage.clearValues();
        return true;
    }

    // Audit I3: an interrupted rollover (history already rolled to today, K_DAY not yet)
    // must not roll the same day twice. Audit B3: last start in the future is reset.
    (:test)
    function testRolloverIdempotentAndSmartLast(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_SCHEMA, 4);
        Application.Storage.setValue(Store.K_DAY, today - 1);
        Application.Storage.setValue(Store.K_TOTAL, 1250);
        Application.Storage.setValue(Store.K_HISTORY, [1, 2, 3, 4, 5, 6, 77]);
        Application.Storage.setValue(Store.K_HIST_DAY, today);       // already rolled
        Store.load();
        Test.assertEqual(Store.total, 0);
        Test.assertEqual(Store.history[29], 77);                     // not rolled again
        Test.assertEqual(Store.history[23], 1);
        Test.assertEqual(Store.lifetime, 0);                         // nor counted
        Test.assert(!WaterLogic.shouldRoll(today, today));
        Test.assert(WaterLogic.shouldRoll(today - 1, today));
        Test.assert(WaterLogic.shouldRoll(-1, today));
        // Normal rollover writes the history day.
        Application.Storage.setValue(Store.K_DAY, today - 1);
        Application.Storage.setValue(Store.K_TOTAL, 1250);
        Application.Storage.setValue(Store.K_HIST_DAY, today - 1);
        Store.load();
        Test.assertEqual(Store.history[29], 50);
        Test.assertEqual(Store.lifetime, 1250);
        Test.assertEqual(Reminder.readNum(Store.K_HIST_DAY, 0, 0x7FFFFFFF, -1), today);
        // Smart goal: a last start far in the future is invalid; the day is recounted.
        Application.Storage.setValue(Store.K_SMART, true);
        Application.Storage.setValue(Store.K_SMART_LAST, 0x7FFFFFF0);
        Application.Storage.setValue(Store.K_SMART_EXTRA, 900);
        Store.load();
        Store.applySmart();
        Test.assert(Store.smartLast < 0x7FFFFFF0);
        Test.assert(Store.smartExtra <= WaterLogic.SMART_MAX);
        Application.Storage.clearValues();
        return true;
    }

    // 0.5.0: the units choice only changes the display; stored values never change.
    (:test)
    function testUnitsChoice(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        Application.Storage.setValue(Store.K_GOAL, 2500);
        Application.Storage.setValue(Store.K_BOTTLE, 500);
        Application.Storage.setValue(Store.K_WEIGHT, 700);
        Store.load();
        Units.init();
        Test.assertEqual(Store.units, Reminder.UNITS_AUTO);          // absent = automatic
        Test.assertEqual(Reminder.imperial(), Reminder.deviceImperial());
        Store.setUnits(Reminder.UNITS_IMPERIAL);
        Test.assert(Reminder.imperial());
        Test.assert(Units.imp);
        Test.assertEqual(Units.vol(500), "17 " + Units.volUnit());
        Store.setUnits(Reminder.UNITS_METRIC);
        Test.assert(!Reminder.imperial());
        Test.assert(!Units.imp);
        Test.assertEqual(Units.vol(500), "500 " + Units.volUnit());
        Store.setUnits(7);                                           // invalid: ignored
        Test.assertEqual(Store.units, Reminder.UNITS_METRIC);
        Store.load();
        Test.assertEqual(Store.goal, 2500);                          // nothing converted
        Test.assertEqual(Store.bottle, 500);
        Test.assertEqual(Store.weight, 700);
        Test.assertEqual(Store.units, Reminder.UNITS_METRIC);
        Application.Storage.setValue(Reminder.K_UNITS, "x");         // invalid stored -> automatic
        Test.assertEqual(Reminder.imperial(), Reminder.deviceImperial());
        Test.assert(Reminder.imperialFor(Reminder.UNITS_IMPERIAL));
        Test.assert(!Reminder.imperialFor(Reminder.UNITS_METRIC));
        Store.setUnits(Reminder.UNITS_AUTO);
        Units.init();
        Application.Storage.clearValues();
        return true;
    }

    // Build capability: page dots side (left only where monkey.jungle says so). Since
    // 1.2.0 sounds are not tied to the dots: every device with dots on the left (UP/DOWN)
    // also has sounds; only vivoactive 5/6 have neither.
    (:test)
    function testCapsDots(logger as Test.Logger) as Boolean {
        logger.debug("Caps.DOTS_LEFT = " + Caps.DOTS_LEFT.toString());
        Test.assert(!Caps.DOTS_LEFT || Caps.SOUNDS);
        return true;
    }

    // Every storage key is unique across Store and Reminder (review 18).
    (:test)
    function testKeysUnique(logger as Test.Logger) as Boolean {
        var keys = [Store.K_SCHEMA, Store.K_TOTAL, Store.K_DAY, Store.K_GOAL, Store.K_WEIGHT,
            Store.K_STREAK, Store.K_BEST, Store.K_LAST_GOAL_DAY, Store.K_VIBRATION,
            Store.K_PREV_STREAK, Store.K_PREV_LAST, Store.K_PREV_BEST, Store.K_GOAL_ANIM_DAY,
            Reminder.K_NOTIF_ON, Reminder.K_NOTIF_MODE, Reminder.K_NOTIF_START, Reminder.K_NOTIF_END,
            Reminder.K_NOTIF_INTERVAL, Reminder.K_LAST_LOG, Reminder.K_LAST_REMIND, Store.K_SOUNDS,
            Store.K_UNDO, Store.K_TIP_HOLD, Store.K_BOTTLE, Store.K_LAST_ACTION, Store.K_HISTORY,
            Store.K_SMART, Store.K_SMART_EXTRA, Store.K_SMART_LAST, Store.K_HIST_DAY, Reminder.K_UNITS,
            Reminder.K_NIGHT_DAY, Reminder.K_REG_AT, Reminder.K_PACE, Store.K_HIST_ML, Store.K_LIFETIME,
            Store.K_BEST_DAY_ML, Store.K_BEST_DAY, Store.K_MEDALS, Store.K_QUICK, Store.K_LOG,
            Store.K_NOTIF_DAYS, Store.K_PAUSE_DAY, Store.K_TONE_GOAL, Store.K_TONE_BEST,
            Store.K_TONE_MEDAL] as Array<Number>;
        for (var i = 0; i < keys.size(); i++) {
            for (var j = i + 1; j < keys.size(); j++) {
                if (keys[i] == keys[j]) {
                    logger.error("duplicate key " + keys[i].toString());
                    return false;
                }
            }
            Test.assert(keys[i] != 38);     // reserved (dropped before release)
        }
        return true;
    }

    // Invalid values of the v5 keys fall back to their defaults without touching the rest (M8).
    (:test)
    function testInvalidV5(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_SCHEMA, 5);
        Application.Storage.setValue(Store.K_DAY, today);
        Application.Storage.setValue(Store.K_TOTAL, 800);
        Application.Storage.setValue(Store.K_HIST_DAY, today);
        Application.Storage.setValue(Store.K_HISTORY, [1, 2, 3]);           // wrong size
        Application.Storage.setValue(Store.K_HIST_ML, "x");
        Application.Storage.setValue(Store.K_MEDALS, 99);                   // > 31
        Application.Storage.setValue(Store.K_LIFETIME, -5);
        Application.Storage.setValue(Store.K_BEST_DAY_ML, 2000);            // without K_BEST_DAY
        Application.Storage.setValue(Reminder.K_PACE, 3);
        Application.Storage.setValue(Reminder.K_NIGHT_DAY, "y");
        Store.load();
        Test.assertEqual(Store.total, 800);
        Test.assertEqual(Store.history.size(), 30);
        Test.assertEqual(Store.history[29], WaterLogic.HIST_NONE);
        Test.assertEqual(Store.histMl[0], WaterLogic.HIST_NONE);
        Test.assertEqual(Store.medals, 0);
        Test.assertEqual(Store.lifetime, 0);
        Test.assertEqual(Store.bestDayMl, -1);
        Test.assert(Store.pace);
        Test.assertEqual(Reminder.readNum(Reminder.K_NIGHT_DAY, 0, Reminder.DAY_MAX, -1), -1);
        // Best day in the future is invalid (M2).
        Application.Storage.setValue(Store.K_BEST_DAY_ML, 2000);
        Application.Storage.setValue(Store.K_BEST_DAY, today + 5);
        Store.load();
        Test.assertEqual(Store.bestDayMl, -1);
        Test.assertEqual(Store.bestDay, -1);
        // Best day including today: a tie keeps the older date (review B2).
        Application.Storage.setValue(Store.K_BEST_DAY_ML, 800);
        Application.Storage.setValue(Store.K_BEST_DAY, today - 3);
        Store.load();
        Test.assertEqual(Store.bestDayNow()[1], today - 3);
        Store.addWater(100);
        Test.assertEqual(Store.bestDayNow()[0], 900);
        Test.assertEqual(Store.bestDayNow()[1], today);
        // Custom mode with an invalid interval: one rule for the window (review B3).
        Application.Storage.setValue(Reminder.K_NOTIF_MODE, Reminder.MODE_CUSTOM);
        Application.Storage.setValue(Reminder.K_NOTIF_START, 600);
        Application.Storage.setValue(Reminder.K_NOTIF_END, 1200);
        Application.Storage.setValue(Reminder.K_NOTIF_INTERVAL, 50);
        Store.load();
        var sch = Reminder.schedule();
        Test.assertEqual(Store.effStart(), sch[0]);
        Test.assertEqual(Store.effEnd(), sch[1]);
        Test.assertEqual(Store.intervalMin(), sch[2]);
        Application.Storage.clearValues();
        return true;
    }

    // ---- 1.1.0 ----

    // Today's log in Store: time of each entry, delete any, "Earlier", undo, reset.
    (:test)
    function testStoreLog(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_GOAL, 1000);
        Store.load();
        Store.addWater(300);
        Store.addWater(500);
        Store.addWater(400);
        Test.assertEqual(Store.log.size(), 3);
        Test.assertEqual(Store.before(), 0);
        Test.assertEqual(Store.currentStreak(), 1);
        var mid = Store.log[1];
        Test.assert(WaterLogic.logMin(mid) < WaterLogic.LOG_UNKNOWN);
        // Delete the middle one: total and streak follow, the list keeps the others.
        Test.assertEqual(Store.deleteEntry(mid), 500);
        Test.assertEqual(Store.total, 700);
        Test.assertEqual(Store.currentStreak(), 0);
        Test.assertEqual(Store.log.size(), 2);
        Test.assertEqual(Reminder.readNum(Store.K_TOTAL, 0, 99999, -1), 700);
        Test.assert(Reminder.readNum(Reminder.K_LAST_LOG, 0, 0x7FFFFFFF, -1) > 0);
        // Gone already: nothing changes.
        Test.assertEqual(Store.deleteEntry(mid), 0);
        Test.assertEqual(Store.total, 700);
        // Deleting the only timed entry clears the last log (audit M1).
        Store.resetToday();
        Store.addWater(100);
        Test.assert(Application.Storage.getValue(Reminder.K_LAST_LOG) != null);
        Test.assertEqual(Store.undoLast(), 100);
        Test.assert(Application.Storage.getValue(Reminder.K_LAST_LOG) == null);
        Store.addWater(300);
        Store.addWater(500);
        Store.addWater(400);
        Store.deleteEntry(Store.log[1]);
        // Quick undo = newest entry.
        Test.assertEqual(Store.undoLast(), 400);
        Test.assertEqual(Store.total, 300);
        // "Earlier": total above the log (e.g. 31st entry, lost log write).
        Application.Storage.setValue(Store.K_TOTAL, 900);
        Store.load();
        Test.assertEqual(Store.before(), 600);
        Test.assertEqual(Store.undoLast(), 300);
        Test.assertEqual(Store.undoLast(), 0);           // "Earlier" is not deletable
        Test.assertEqual(Store.total, 600);
        // 31 additions: 30 entries, the first one becomes "Earlier".
        Store.resetToday();
        Test.assertEqual(Store.log.size(), 0);
        for (var i = 0; i < 31; i++) {
            Store.addWater(100);
        }
        Test.assertEqual(Store.log.size(), 30);
        Test.assertEqual(Store.before(), 100);
        Test.assertEqual(Store.total, 3100);
        // Day turned while confirming: nothing deleted.
        var e = Store.log[0];
        Application.Storage.setValue(Store.K_DAY, today - 1);
        Store.day = today - 1;
        Test.assertEqual(Store.deleteEntry(e), 0);
        Test.assertEqual(Store.total, 0);
        Test.assertEqual(Store.log.size(), 0);
        Application.Storage.clearValues();
        return true;
    }

    // v5 -> v6: undo stack -> log with unknown times, old key deleted, idempotent.
    (:test)
    function testMigrationV6(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var today = Store.today();
        Application.Storage.setValue(Store.K_SCHEMA, 5);
        Application.Storage.setValue(Store.K_DAY, today);
        Application.Storage.setValue(Store.K_HIST_DAY, today);
        Application.Storage.setValue(Store.K_TOTAL, 1500);
        Application.Storage.setValue(Store.K_UNDO, [250, 750]);
        Store.load();
        Test.assertEqual(Reminder.readNum(Store.K_SCHEMA, 0, 100, -1), Store.SCHEMA_VERSION);
        Test.assert(Application.Storage.getValue(Store.K_UNDO) == null);
        Test.assertEqual(Store.log.size(), 2);
        Test.assertEqual(WaterLogic.logMin(Store.log[1]), WaterLogic.LOG_UNKNOWN);
        Test.assertEqual(peek(), 750);
        Test.assertEqual(Store.before(), 500);
        Test.assertEqual(TodayLog.time(WaterLogic.LOG_UNKNOWN), "--:--");
        // Interrupted after writing the log: a retry never overwrites it.
        Application.Storage.setValue(Store.K_SCHEMA, 5);
        Application.Storage.setValue(Store.K_UNDO, [100]);
        Store.load();
        Test.assertEqual(Store.log.size(), 2);
        Test.assert(Application.Storage.getValue(Store.K_UNDO) == null);
        // Untouched defaults: all days, no pause, default amounts.
        Test.assertEqual(Store.daysMask, Reminder.DAYS_ALL);
        Test.assert(!Store.paused());
        Test.assert(!Store.quickCustom());
        Application.Storage.clearValues();
        return true;
    }

    // Quick amounts: validation, defaults per unit, small cup, edit / add / remove / reset.
    (:test)
    function testQuick(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        var c = Reminder.cleanQuick([500, 200, "x", 500, 40, 1600, 300, 250, 750, 1000, 1500]);
        Test.assertEqual(c.size(), 6);
        Test.assertEqual(c[0], 200);
        Test.assertEqual(c[5], 1000);
        Test.assertEqual(Reminder.cleanQuick(null).size(), 0);
        Test.assertEqual(Reminder.quick(false)[0], 200);
        Test.assertEqual(Reminder.quick(false).size(), 6);
        Test.assertEqual(Reminder.quick(true)[0], 237);                 // 8 oz
        Test.assertEqual(Reminder.quick(true)[5], 946);                 // 32 oz
        Application.Storage.setValue(Reminder.K_QUICK, "bad");
        Test.assertEqual(Reminder.quick(false)[1], 250);                // invalid -> default
        // Small cup: first one that does not show as the bottle.
        Test.assertEqual(Reminder.smallCup([200, 250], 500, false), 200);
        Test.assertEqual(Reminder.smallCup([500, 750], 500, false), 750);
        Test.assertEqual(Reminder.smallCup([500], 500, false), -1);
        Test.assertEqual(Reminder.smallCup([480, 700], 500, true), 480);   // 16 oz vs 17 oz
        Test.assertEqual(Reminder.smallCup([490, 700], 500, true), 700);   // both 17 oz
        // Store: edit keeps the order, no repeats, add up to 6, remove keeps 1, reset.
        Application.Storage.clearValues();
        Store.load();
        Store.units = Reminder.UNITS_METRIC;
        Store.setQuick(250, 1500);
        var q = Store.quick();
        Test.assert(Store.quickCustom());
        Test.assertEqual(q[q.size() - 1], 1500);
        Test.assertEqual(q.size(), 6);
        Store.setQuick(-1, 100);                    // full list: does not grow
        Test.assertEqual(Store.quick().size(), 6);
        Store.setQuick(200, 300);                   // already there: no repeat
        Test.assertEqual(Store.quick().size(), 5);
        Test.assertEqual(Store.quick()[0], 300);
        Store.setQuick(-1, 50);
        Test.assertEqual(Store.quick()[0], 50);
        for (var i = 0; i < 10; i++) {
            Store.removeQuick(Store.quick()[0]);
        }
        Test.assertEqual(Store.quick().size(), 1);
        Store.resetQuick();
        Test.assert(!Store.quickCustom());
        Test.assertEqual(Store.quick()[0], 200);
        Test.assertEqual(Reminder.QUICK_ML[0], 200);    // the default constant is never changed
        // The bottle range is inside the quick range: both buttons pass the action check.
        Test.assert(Reminder.BOTTLE_MIN >= Reminder.QUICK_MIN && Reminder.BOTTLE_MAX <= Reminder.QUICK_MAX);
        Test.assert(WaterLogic.actionId([Reminder.ACTION_ADD, 1, 5, Reminder.QUICK_MAX], 1, -1) != null);
        Test.assert(WaterLogic.actionId([Reminder.ACTION_ADD, 1, 5, Reminder.QUICK_MAX + 1], 1, -1) == null);
        Application.Storage.clearValues();
        return true;
    }

    // Active days and "Pause today" (step 1b) and the glance's next reminder.
    (:test)
    function testDaysPause(logger as Test.Logger) as Boolean {
        Application.Storage.clearValues();
        // Day 100 is a Saturday, 101 Sunday, 102 Monday.
        Test.assertEqual(Reminder.weekday(100), 6);
        Test.assert(Reminder.dayActive(Reminder.DAYS_ALL, -1, 100));
        Test.assert(!Reminder.dayActive(Reminder.DAYS_WEEKDAYS, -1, 100));
        Test.assert(Reminder.dayActive(Reminder.DAYS_WEEKDAYS, -1, 102));
        Test.assert(Reminder.dayActive(Reminder.DAYS_WEEKEND, -1, 100));
        Test.assert(!Reminder.dayActive(Reminder.DAYS_ALL, 102, 102));   // paused today
        Test.assert(Reminder.dayActive(Reminder.DAYS_ALL, 101, 102));    // yesterday's pause is over
        Test.assert(!Reminder.dayActive(0, -1, 102));            // empty mask (invalid) = off
        var day0 = 1000000 * 60;
        var reg = day0 + 8 * 3600 + 600;
        var sch = [480, 1320, 60] as [Number, Number, Number];
        // Saturday 9:00, weekdays only: Monday 8:10.
        var n = Reminder.nextRemind(day0 + 9 * 3600, day0, 100, sch, reg, -1, -1, false, Reminder.DAYS_WEEKDAYS, -1);
        Test.assertEqual((n - day0) / 60, 2 * 1440 + 490);
        // Paused today: tomorrow's first.
        n = Reminder.nextRemind(day0 + 9 * 3600, day0, 102, sch, reg, -1, -1, false, Reminder.DAYS_ALL, 102);
        Test.assertEqual((n - day0) / 60, 1440 + 490);
        Test.assertEqual(Reminder.nextRemind(day0, day0, 102, sch, reg, -1, -1, false, 0, -1), -1);
        // Store: pause today only, cleared by turning reminders on; days never empty.
        Store.load();
        Store.setPause(true);
        Test.assert(Store.paused());
        Test.assert(!Reminder.dayOn(Store.today()));
        Store.setNotifOn(false);
        Test.assert(Store.paused());
        Store.setNotifOn(true);
        Test.assert(!Store.paused());
        Test.assert(Reminder.dayOn(Store.today()));
        Test.assert(!Store.setDays(0));
        Test.assertEqual(Store.daysMask, Reminder.DAYS_ALL);
        var off = Reminder.DAYS_ALL & ~(1 << Reminder.weekday(Store.today()));
        Test.assert(Store.setDays(off));
        Test.assert(!Store.todayActive());
        Test.assert(!Reminder.dayOn(Store.today()));
        // Post-workout question: inactive day still asks; paused or off does not (beta 1.1.0).
        Test.assert(Reminder.postOn(Store.today()));
        Store.setPause(true);
        Test.assert(!Reminder.postOn(Store.today()));
        Store.setPause(false);
        Store.setNotifOn(false);
        Test.assert(!Reminder.postOn(Store.today()));
        Application.Storage.setValue(Reminder.K_NOTIF_DAYS, 500);       // invalid -> all
        Test.assertEqual(Reminder.daysMask(), Reminder.DAYS_ALL);
        Application.Storage.setValue(Reminder.K_NOTIF_DAYS, 0);         // never written: all (M2)
        Test.assertEqual(Reminder.daysMask(), Reminder.DAYS_ALL);
        Application.Storage.clearValues();
        return true;
    }
}
