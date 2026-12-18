// Timer-model tests for the OMR (M5a): 180-min answering inside the optional
// 195-min window, pause forbidden in exam mode, per-question accumulation and
// MM:SS formatting. The clock is injected; no real timers are used.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_companion/feature/omr/omr_timer.dart';

void main() {
  late DateTime now;
  DateTime clock() => now;

  setUp(() {
    now = DateTime.utc(2026, 1, 1, 9);
  });

  void advance(Duration duration) {
    now = now.add(duration);
  }

  test('180-minute answering counts down and formats MM:SS', () {
    final timer = OmrTimer(clock: clock)..start();

    expect(timer.remaining, const Duration(minutes: 180));
    expect(timer.remainingFormatted, '180:00');

    advance(const Duration(minutes: 60));
    expect(timer.remaining, const Duration(minutes: 120));
    expect(timer.remainingFormatted, '120:00');

    advance(const Duration(minutes: 120));
    expect(timer.remaining, Duration.zero);
    expect(timer.isExpired, isTrue);
    expect(timer.remainingFormatted, '00:00');
  });

  test(
    'window (195) vs answering (180): the window binds when it runs out',
    () {
      final timer = OmrTimer(
        windowDuration: const Duration(minutes: 195),
        clock: clock,
      );
      timer.startWindow();
      advance(const Duration(minutes: 20)); // Formalities before answering.
      timer.startAnswering();
      advance(const Duration(minutes: 170)); // t = 190 since the window opened.

      expect(timer.answeringRemaining, const Duration(minutes: 10));
      expect(timer.windowRemaining, const Duration(minutes: 5));
      expect(timer.remaining, const Duration(minutes: 5));
      expect(timer.remainingFormatted, '05:00');

      advance(const Duration(minutes: 5));
      expect(timer.windowRemaining, Duration.zero);
      expect(timer.remaining, Duration.zero);
    },
  );

  test('answering time binds while the window still has room', () {
    final timer = OmrTimer(
      windowDuration: const Duration(minutes: 195),
      clock: clock,
    )..start();
    advance(const Duration(minutes: 60));

    expect(timer.windowRemaining, const Duration(minutes: 135));
    expect(timer.answeringRemaining, const Duration(minutes: 120));
    expect(timer.remaining, const Duration(minutes: 120));
  });

  test('pause throws in exam mode', () {
    final timer = OmrTimer(clock: clock)..start();

    expect(timer.pause, throwsStateError);
    expect(timer.isPaused, isFalse);
  });

  test('allowed pause freezes answering but not the exam window', () {
    final timer = OmrTimer(
      windowDuration: const Duration(minutes: 195),
      clock: clock,
      allowPause: true,
    )..start();

    advance(const Duration(minutes: 10));
    timer.pause();
    advance(const Duration(minutes: 5));

    expect(timer.answeringRemaining, const Duration(minutes: 170));
    expect(timer.windowRemaining, const Duration(minutes: 180));
    expect(timer.remaining, const Duration(minutes: 170));

    timer.resume();
    advance(const Duration(minutes: 1));
    expect(timer.answeringRemaining, const Duration(minutes: 169));
  });

  test('per-question time accumulates across revisits', () {
    final timer = OmrTimer(clock: clock)..start();

    timer.enterQuestion(0);
    advance(const Duration(seconds: 30));
    timer.enterQuestion(1);
    advance(const Duration(seconds: 20));
    timer.enterQuestion(0);
    advance(const Duration(seconds: 10));

    expect(timer.timeSpentOn(0), const Duration(seconds: 40));
    expect(timer.timeSpentOn(1), const Duration(seconds: 20));
    expect(timer.questionElapsed, const Duration(seconds: 10));
    expect(timer.snapshotTimeSpent(), <int, Duration>{
      0: const Duration(seconds: 40),
      1: const Duration(seconds: 20),
    });
  });

  test('restoreQuestionTime seeds banked time across a resume', () {
    final timer = OmrTimer(clock: clock)..start();

    timer.enterQuestion(0);
    advance(const Duration(seconds: 40));
    timer.enterQuestion(1);

    // A resumed timer starts empty; the draft's banked totals come back.
    final resumed = OmrTimer(clock: clock)
      ..start()
      ..restoreQuestionTime(<int, Duration>{
        0: const Duration(seconds: 40),
        1: const Duration(seconds: 20),
      });
    expect(resumed.timeSpentOn(0), const Duration(seconds: 40));

    resumed.enterQuestion(1);
    advance(const Duration(seconds: 5));
    expect(resumed.timeSpentOn(1), const Duration(seconds: 25));
  });

  test('finish freezes the countdown', () {
    final timer = OmrTimer(clock: clock)..start();

    advance(const Duration(minutes: 60));
    timer.finish();
    advance(const Duration(minutes: 30));

    expect(timer.remaining, const Duration(minutes: 120));
    expect(timer.isFinished, isTrue);
  });

  test('formatMmSs clamps negatives and truncates sub-second parts', () {
    expect(formatMmSs(Duration.zero), '00:00');
    expect(formatMmSs(const Duration(minutes: 2, seconds: 5)), '02:05');
    expect(formatMmSs(const Duration(seconds: -5)), '00:00');
    expect(formatMmSs(const Duration(seconds: 59, milliseconds: 900)), '00:59');
  });
}
