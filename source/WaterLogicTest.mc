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
    function testNoCapAndUndoStack(logger as Test.Logger) as Boolean {
        Test.assertEqual(WaterLogic.addable(2400, 750), 750);       // passes the goal
        Test.assertEqual(WaterLogic.addable(99900, 500), 99);       // TOTAL_MAX only
        Test.assertEqual(WaterLogic.addable(99999, 500), 0);
        Test.assertEqual(WaterLogic.addable(0, -5), 0);
        var st = [] as Array<Number>;
        for (var i = 1; i <= 6; i++) {
            st = WaterLogic.pushUndo(st, i * 100);
        }
        Test.assertEqual(st.size(), 5);                             // last 5 only
        Test.assertEqual(st[0], 200);
        Test.assertEqual(st[4], 600);
        // Storage validation: bad entries dropped, never more than the total.
        var c = WaterLogic.cleanUndo([100, "x", -3, 250, 0, 500], 2000);
        Test.assertEqual(c.size(), 3);
        Test.assertEqual(WaterLogic.cleanUndo([300, 300, 300], 650).size(), 2);
        Test.assertEqual(WaterLogic.cleanUndo("bad", 1000).size(), 0);
        Test.assertEqual(WaterLogic.cleanUndo(null, 1000).size(), 0);
        return true;
    }

    (:test)
    function testRecordAndAnimFlags(logger as Test.Logger) as Boolean {
        var G = WaterLogic.ANIM_GOAL;
        var B = WaterLogic.ANIM_BEST;
        Test.assert(!WaterLogic.isNewRecord(0, 1));   // first day is not a record
        Test.assert(WaterLogic.isNewRecord(1, 2));
        Test.assert(!WaterLogic.isNewRecord(5, 5));
        Test.assertEqual(WaterLogic.animFlags(true, false, 0, 1), G);
        Test.assertEqual(WaterLogic.animFlags(true, false, 3, 4), G | B);
        Test.assertEqual(WaterLogic.animFlags(true, true, 3, 4), 0);   // already shown today
        Test.assertEqual(WaterLogic.animFlags(false, false, 3, 4), 0);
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
        Test.assertEqual(WaterLogic.animCues(true, true, true), V | T);
        Test.assertEqual(WaterLogic.animCues(true, true, false), V);    // device without app sounds
        Test.assertEqual(WaterLogic.animCues(false, true, true), T);
        Test.assertEqual(WaterLogic.animCues(true, false, true), V);
        Test.assertEqual(WaterLogic.animCues(false, false, false), 0);
        return true;
    }

    // Build capability from monkey.jungle (true only on the devices listed there).
    (:test)
    function testCapsSounds(logger as Test.Logger) as Boolean {
        logger.debug("Caps.SOUNDS = " + Caps.SOUNDS.toString());
        Test.assertEqual(WaterLogic.animCues(true, true, Caps.SOUNDS) & WaterLogic.CUE_TONE,
            Caps.SOUNDS ? WaterLogic.CUE_TONE : 0);
        return true;
    }

    (:test)
    function testShouldRemind(logger as Test.Logger) as Boolean {
        var now = 1000000;
        var iv = 3600;
        // nowMin, start, end, total, goal, nowSec, lastLog, lastRemind, interval, activity
        Test.assert(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, -1, -1, iv, false));
        Test.assert(!Reminder.shouldRemind(479, 480, 1320, 1000, 2500, now, -1, -1, iv, false));   // before window
        Test.assert(!Reminder.shouldRemind(1321, 480, 1320, 1000, 2500, now, -1, -1, iv, false));  // after window
        Test.assert(Reminder.shouldRemind(1320, 480, 1320, 1000, 2500, now, -1, -1, iv, false));   // end inclusive
        Test.assert(!Reminder.shouldRemind(600, 480, 1320, 2500, 2500, now, -1, -1, iv, false));   // goal met
        Test.assert(!Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, -1, -1, iv, true));    // workout
        Test.assert(!Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, now - 600, -1, iv, false)); // drank 10 min ago
        Test.assert(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, now - iv, -1, iv, false));   // one interval ago
        Test.assert(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, now + 500, -1, iv, false));  // clock moved back
        Test.assert(!Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, -1, now - 60, iv, false));  // duplicate event
        Test.assert(Reminder.shouldRemind(600, 480, 1320, 1000, 2500, now, -1, now - iv + 60, iv, false)); // slightly early event
        Test.assert(Reminder.isValidInterval(90) && !Reminder.isValidInterval(50));
        Test.assert(Reminder.isValidTime(1410) && !Reminder.isValidTime(1415) && !Reminder.isValidTime(1440));
        return true;
    }

    (:test)
    function testSharedKeys(logger as Test.Logger) as Boolean {
        Test.assertEqual(Store.K_TOTAL, Reminder.K_TOTAL);
        Test.assertEqual(Store.K_DAY, Reminder.K_DAY);
        Test.assertEqual(Store.K_GOAL, Reminder.K_GOAL);
        Test.assertEqual(Store.K_BOTTLE, Reminder.K_BOTTLE);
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
        Test.assert(Store.sounds);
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
        Test.assertEqual(Store.undoPeek(), 0);       // no total today: nothing to undo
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
        Test.assertEqual(Store.undoPeek(), 500);
        Test.assertEqual(Store.undoLast(), 500);
        Test.assertEqual(Store.total, 1500);
        Test.assertEqual(Store.currentStreak(), 3);              // still above the goal
        Test.assertEqual(Store.undoLast(), 750);                 // below the goal again
        Test.assertEqual(Store.total, 750);
        Test.assertEqual(Store.currentStreak(), 2);              // streak back
        Test.assertEqual(Store.best, 2);
        Test.assertEqual((Application.Storage.getValue(Store.K_UNDO) as Array).size(), 1);
        // Crossing again: streak counted again, no second celebration today.
        Test.assertEqual(Store.addWater(300), 300);
        Test.assert(Store.lastCrossed);
        Test.assertEqual(Store.lastAnim, 0);
        Test.assertEqual(Store.currentStreak(), 3);
        // Reset today empties the stack.
        Store.resetToday();
        Test.assertEqual(Store.undoPeek(), 0);
        Test.assertEqual(Store.undoLast(), 0);
        Test.assertEqual(Store.total, 0);
        // Day rollover empties the stack.
        Store.addWater(200);
        Application.Storage.setValue(Store.K_DAY, today - 1);
        Store.load();
        Test.assertEqual(Store.total, 0);
        Test.assertEqual(Store.undoPeek(), 0);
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
        Test.assert(!Store.sounds);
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
        Test.assertEqual(Store.undoPeek(), 0);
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
        Test.assert(WaterLogic.actionId([A, 99, 5000, 500], 100, -1) == null);     // tapped after midnight
        Test.assert(WaterLogic.actionId([Reminder.ACTION_POST, 100, 6000, 750], 100, 5000) != null);
        Test.assert(WaterLogic.actionId([7, 100, 5000, 500], 100, -1) == null);
        Test.assert(WaterLogic.actionId([A, 100, 5000, 50], 100, -1) == null);     // ml out of range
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
        var h = WaterLogic.cleanHistory([10, 20, 30, 40, 50, 60, 70]);
        var r = WaterLogic.rollHistory(h, 100, 140, 101);         // next day
        Test.assertEqual(r.size(), 7);
        Test.assertEqual(r[0], 20);
        Test.assertEqual(r[6], 140);
        r = WaterLogic.rollHistory(h, 100, 80, 103);              // 2 days not opened -> 0
        Test.assertEqual(r[4], 80);
        Test.assertEqual(r[5], 0);
        Test.assertEqual(r[6], 0);
        Test.assertEqual(r[3], 70);
        r = WaterLogic.rollHistory(h, 100, 80, 130);              // long absence
        Test.assertEqual(r[0], 0);
        Test.assertEqual(r[6], 0);
        r = WaterLogic.rollHistory(h, 100, 2000, 107);            // pct clamped; 7-day gap: old day at [0]
        Test.assertEqual(r[0], 999);
        r = WaterLogic.rollHistory(h, -1, 50, 101);               // unknown day: no data
        Test.assertEqual(r[6], N);
        r = WaterLogic.rollHistory(h, 400, 50, 101);              // invalid future day
        Test.assertEqual(r[0], N);
        var c = WaterLogic.cleanHistory([1, "x", -5, 1000, 50, 100, 0]);
        Test.assertEqual(c[1], N);
        Test.assertEqual(c[2], N);
        Test.assertEqual(c[3], N);
        Test.assertEqual(c[4], 50);
        Test.assertEqual(WaterLogic.cleanHistory([1, 2]).size(), 7);
        Test.assertEqual(WaterLogic.cleanHistory(null)[0], N);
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
        Test.assertEqual(h[4], 84);                                // 2100 / 2500
        Test.assertEqual(h[5], 0);
        Test.assertEqual(h[6], 0);
        Test.assertEqual(h[3], WaterLogic.HIST_NONE);
        Test.assertEqual(Store.smartExtra, 0);
        Test.assertEqual(Store.goal, 2000);
        Test.assertEqual((Application.Storage.getValue(Store.K_HISTORY) as Array).size(), 7);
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
        Test.assertEqual(Reminder.readNum(Store.K_SCHEMA, -100, 100000, -99), 4);
        Test.assertEqual(Store.total, 1200);
        Test.assertEqual(Store.goal, 3100);
        Test.assertEqual(Store.weight, 815);                       // no second conversion
        Test.assertEqual(Store.streak, 4);
        Test.assertEqual(Store.best, 8);
        Test.assertEqual(Store.undoPeek(), 500);
        Test.assert(Store.tipSeen);
        Test.assertEqual(Store.bottle, 750);
        Test.assertEqual(Store.lastAction, 777);
        Test.assertEqual(Store.notifInterval, 120);
        Test.assert(!Store.smart);
        Test.assertEqual(Store.dayGoal(), 3100);
        Test.assertEqual(Store.history[0], WaterLogic.HIST_NONE);
        Test.assertEqual(Store.history[6], WaterLogic.HIST_NONE);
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
        Test.assertEqual(Store.history[6], 77);                      // not rolled again
        Test.assertEqual(Store.history[0], 1);
        Test.assert(!WaterLogic.shouldRoll(today, today));
        Test.assert(WaterLogic.shouldRoll(today - 1, today));
        Test.assert(WaterLogic.shouldRoll(-1, today));
        // Normal rollover writes the history day.
        Application.Storage.setValue(Store.K_DAY, today - 1);
        Application.Storage.setValue(Store.K_TOTAL, 1250);
        Application.Storage.setValue(Store.K_HIST_DAY, today - 1);
        Store.load();
        Test.assertEqual(Store.history[6], 50);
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

    // Build capability: page dots side (left only where monkey.jungle says so).
    (:test)
    function testCapsDots(logger as Test.Logger) as Boolean {
        logger.debug("Caps.DOTS_LEFT = " + Caps.DOTS_LEFT.toString());
        Test.assertEqual(Caps.DOTS_LEFT, Caps.SOUNDS);   // both true only on the Forerunner builds
        return true;
    }
}
