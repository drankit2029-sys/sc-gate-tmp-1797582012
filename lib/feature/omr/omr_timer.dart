/// Pure-Dart timer model for OMR attempts (M5a, FEATURE_SET §3-A3/A4).
///
/// Separates the **195-minute exam window** (includes formalities) from the
/// **180-minute answering time**, tracks per-question time, and formats the
/// remaining time as MM:SS. Pausing is not allowed in exam mode; the model
/// throws instead of silently pausing.
///
/// The model owns no [Timer]: the UI ticks it (one second) and asks for the
/// current values. That keeps it VM-testable with an injected clock.
library;

/// Formats a duration as `MM:SS` (total minutes, so 3 hours is `180:00`).
///
/// Negative durations clamp to `00:00`; sub-second parts are truncated.
String formatMmSs(Duration duration) {
  final totalSeconds = duration.inSeconds < 0 ? 0 : duration.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

/// One timed sitting: answering time inside an optional longer window.
class OmrTimer {
  OmrTimer({
    this.answeringDuration = const Duration(minutes: 180),
    this.windowDuration,
    DateTime Function()? clock,
    this.allowPause = false,
  }) : _clock = clock ?? DateTime.now;

  /// Answering time (NEET: 180 minutes).
  final Duration answeringDuration;

  /// Total exam window including formalities (NEET: 195 minutes), or null
  /// when the caller only tracks answering time.
  final Duration? windowDuration;

  /// Exam mode (default) forbids pausing; drills/tests may allow it.
  final bool allowPause;

  final DateTime Function() _clock;

  DateTime? _windowStartedAt;
  DateTime? _answeringStartedAt;
  DateTime? _pausedAt;
  DateTime? _finishedAt;
  Duration _pausedTotal = Duration.zero;

  int? _currentQuestion;
  DateTime? _questionEnteredAt;
  final Map<int, Duration> _questionTime = <int, Duration>{};

  bool get isStarted => _answeringStartedAt != null;

  bool get isPaused => _pausedAt != null;

  bool get isFinished => _finishedAt != null;

  bool get isExpired => isStarted && remaining == Duration.zero;

  /// Wall time since the window opened (formalities included).
  Duration get windowElapsed {
    final start = _windowStartedAt;
    if (start == null) return Duration.zero;
    final end = _finishedAt ?? _clock();
    final elapsed = end.difference(start);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  /// Answering time used; frozen while paused and after finishing.
  Duration get answeringElapsed {
    final start = _answeringStartedAt;
    if (start == null) return Duration.zero;
    final end = _finishedAt ?? _pausedAt ?? _clock();
    final elapsed = end.difference(start) - _pausedTotal;
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  Duration get answeringRemaining =>
      _clamp(answeringDuration - answeringElapsed);

  /// Remaining window time, or the answering time when no window is set.
  Duration get windowRemaining {
    final window = windowDuration;
    if (window == null) return answeringRemaining;
    return _clamp(window - windowElapsed);
  }

  /// The binding countdown: whichever of answering/window ends first.
  Duration get remaining => answeringRemaining <= windowRemaining
      ? answeringRemaining
      : windowRemaining;

  String get remainingFormatted => formatMmSs(remaining);

  String? get windowRemainingFormatted =>
      windowDuration == null ? null : formatMmSs(windowRemaining);

  /// Opens the exam window (formalities) without starting answering time.
  void startWindow() {
    if (_finishedAt != null || _windowStartedAt != null) return;
    _windowStartedAt = _clock();
  }

  /// Starts answering time; also opens the window when it was not opened.
  void startAnswering() {
    if (_finishedAt != null || _answeringStartedAt != null) return;
    final now = _clock();
    _windowStartedAt ??= now;
    _answeringStartedAt = now;
  }

  /// Convenience for the common case where window and answering start
  /// together (or no window is tracked).
  void start() => startAnswering();

  /// Pauses answering time. Throws in exam mode ([allowPause] false).
  void pause() {
    if (!allowPause) {
      throw StateError('Pause is not allowed in exam mode');
    }
    if (_answeringStartedAt == null || _pausedAt != null || isFinished) return;
    final now = _clock();
    _pausedAt = now;
    _flushQuestionTime(now);
  }

  /// Resumes after [pause]. The exam window keeps its wall clock running.
  void resume() {
    final pausedAt = _pausedAt;
    if (pausedAt == null) return;
    if (!allowPause) {
      throw StateError('Pause is not allowed in exam mode');
    }
    final now = _clock();
    _pausedTotal += now.difference(pausedAt);
    _pausedAt = null;
    if (_currentQuestion != null) {
      _questionEnteredAt = now;
    }
  }

  /// Switches the tracked question, banking the time spent on the previous.
  void enterQuestion(int index) {
    if (isFinished) return;
    final now = _pausedAt ?? _clock();
    _flushQuestionTime(now);
    _currentQuestion = index;
    _questionEnteredAt = now;
  }

  /// Time spent on [index], including the in-progress stint.
  Duration timeSpentOn(int index) {
    var total = _questionTime[index] ?? Duration.zero;
    if (index == _currentQuestion && _questionEnteredAt != null) {
      final end = _pausedAt ?? _clock();
      final extra = end.difference(_questionEnteredAt!);
      if (!extra.isNegative) total += extra;
    }
    return total;
  }

  /// Time spent on the current question (zero when none is current).
  /// Time in the CURRENT visit of the open question (a revisit does not
  /// include earlier stints - use [timeSpentOn] for the question total).
  Duration get questionElapsed {
    final entered = _questionEnteredAt;
    if (_currentQuestion == null || entered == null) return Duration.zero;
    final elapsed = (_pausedAt ?? _clock()).difference(entered);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  /// A stable snapshot of every tracked question's time.
  Map<int, Duration> snapshotTimeSpent() {
    final indexes = <int>{..._questionTime.keys, ?_currentQuestion};
    return <int, Duration>{
      for (final index in indexes) index: timeSpentOn(index),
    };
  }

  /// Seeds previously banked per-question time (draft resume).
  ///
  /// The in-progress stint of the current question is untouched: restored
  /// time is added to the banked totals, so [timeSpentOn] after resume keeps
  /// counting from the saved value instead of restarting at zero.
  void restoreQuestionTime(Map<int, Duration> spent) {
    for (final entry in spent.entries) {
      if (entry.value.isNegative) continue;
      _questionTime[entry.key] =
          (_questionTime[entry.key] ?? Duration.zero) + entry.value;
    }
  }

  /// Stops the clock; remaining time freezes.
  void finish() {
    if (isFinished) return;
    final now = _pausedAt ?? _clock();
    _flushQuestionTime(now);
    _finishedAt = now;
    _currentQuestion = null;
    _questionEnteredAt = null;
  }

  void _flushQuestionTime(DateTime at) {
    final index = _currentQuestion;
    final entered = _questionEnteredAt;
    if (index == null || entered == null) return;
    final spent = at.difference(entered);
    if (!spent.isNegative) {
      _questionTime[index] = (_questionTime[index] ?? Duration.zero) + spent;
    }
    _questionEnteredAt = at;
  }

  static Duration _clamp(Duration value) =>
      value.isNegative ? Duration.zero : value;
}
