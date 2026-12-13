import 'package:flutter/foundation.dart';

import 'catalog.dart';
import 'movement_guide.dart';
import 'training_log.dart';

enum GuideMoment {
  prepare,
  motion,
  position,
  hold,
  exit,
  swap,
  confirm,
  rest,
  done
}

class GuidedWorkout extends ChangeNotifier {
  GuidedWorkout({
    required this.exercise,
    required this.guide,
    required this.settings,
    int Function()? milliseconds,
    this.onCue,
    this.onSilence,
  }) : _milliseconds = milliseconds;

  final Exercise exercise;
  final MovementGuide guide;
  final GuideSettings settings;
  final void Function(GuideVoice voice)? onCue;
  final VoidCallback? onSilence;
  final int Function()? _milliseconds;
  final Stopwatch _clock = Stopwatch()..start();

  GuideMoment _moment = GuideMoment.prepare;
  int _group = 1;
  int _phase = 0;
  int _left = 0;
  int _right = 0;
  int _confirmed = 0;
  int _transition = 0;
  int? _deadline;
  int? _length;
  int? _pausedRemaining;
  bool _rightSide = false;
  bool _muted = false;
  bool _started = false;

  GuideMoment get moment => _moment;
  int get group => _group;
  int get confirmed => _confirmed;
  bool get rightSide => _rightSide;
  bool get muted => _muted;
  bool get paused => _pausedRemaining != null;
  bool get isHoldingExercise => exercise.measure == Measure.seconds;
  bool get hasTimer => _deadline != null;
  int get _now => _milliseconds?.call() ?? _clock.elapsedMilliseconds;
  int get completedInSide => _rightSide ? _right : _left;
  bool get canSwitchEarly =>
      exercise.perSide &&
      !_rightSide &&
      (_moment == GuideMoment.prepare || _moment == GuideMoment.motion);

  GuidePhase? get phase => switch (_moment) {
        GuideMoment.motion => guide.phases[_phase],
        GuideMoment.position => guide.phases[0],
        GuideMoment.hold => guide.phases[1],
        GuideMoment.exit => guide.phases[2],
        _ => null,
      };

  int? get fromPose => _moment == GuideMoment.motion
      ? (_phase == 0 ? 0 : guide.phases[_phase - 1].pose)
      : null;

  int? get remainingMs {
    if (_pausedRemaining case final remaining?) return remaining;
    if (_deadline case final until?) return (until - _now).clamp(0, _length!);
    return null;
  }

  double? get progress {
    final remaining = remainingMs;
    return remaining == null ? null : 1 - remaining / _length!;
  }

  bool get canEndSet => switch (_moment) {
        GuideMoment.prepare ||
        GuideMoment.motion ||
        GuideMoment.position ||
        GuideMoment.hold ||
        GuideMoment.swap =>
          true,
        _ => false,
      };

  SetValues get proposedValues => exercise.perSide
      ? SetValues.sides(
          left: _left == 0 ? null : _left, right: _right == 0 ? null : _right)
      : SetValues.single(_left);

  void start({bool startPaused = false}) {
    if (_started) return;
    _started = true;
    _prepare(_now);
    _publish(startPaused: startPaused);
  }

  void tick() {
    if (!hasTimer || paused) return;
    final transition = _transition;
    _advanceDue(_now);
    if (transition != _transition) _speak();
    notifyListeners();
  }

  void pause() {
    if (paused) return;
    final now = _now;
    _advanceDue(now);
    if (_deadline case final deadline?) {
      _pausedRemaining = (deadline - now).clamp(0, _length!);
    }
    onSilence?.call();
    notifyListeners();
  }

  void resume() {
    if (_pausedRemaining case final remaining?) {
      _deadline = _now + remaining;
      _pausedRemaining = null;
      // Resume the interval without replaying a cue into its remaining time.
      notifyListeners();
    }
  }

  void toggleMute() {
    _muted = !_muted;
    if (_muted) onSilence?.call();
    notifyListeners();
  }

  void startHold() {
    if (_moment != GuideMoment.position) return;
    _set(GuideMoment.hold, _now, milliseconds: settings.target * 1000);
    _publish();
  }

  void finishExit() {
    if (_moment != GuideMoment.exit) return;
    _set(GuideMoment.confirm, _now);
    _publish();
  }

  void finishLeftSide() {
    if (!canSwitchEarly) return;
    final now = _now;
    if (!paused) _advanceDue(now);
    _set(GuideMoment.swap, now);
    _publish();
  }

  void startOtherSide() {
    if (_moment != GuideMoment.swap) return;
    _rightSide = true;
    _prepare(_now);
    _publish();
  }

  void endSet() {
    final now = _now;
    if (!paused) _advanceDue(now);
    if (!canEndSet) {
      _publish();
      return;
    }
    if (_moment == GuideMoment.hold) {
      _left = (_length! - remainingMs!) ~/ 1000;
      _set(GuideMoment.exit, now);
    } else {
      _set(GuideMoment.confirm, now);
    }
    _publish();
  }

  void confirmSet({required bool saved, bool startPaused = false}) {
    if (_moment != GuideMoment.confirm) return;
    if (saved) _confirmed++;
    final now = _now;
    if (_group == settings.groups) {
      _set(GuideMoment.done, now);
    } else if (settings.restSeconds == 0) {
      _nextGroup(now);
    } else {
      _set(GuideMoment.rest, now, milliseconds: settings.restSeconds * 1000);
    }
    _publish(startPaused: startPaused);
  }

  void skipRest() {
    if (_moment != GuideMoment.rest) return;
    _nextGroup(_now);
    _publish();
  }

  void _prepare(int now) {
    _phase = 0;
    if (isHoldingExercise) {
      _set(GuideMoment.position, now);
    } else {
      _set(GuideMoment.prepare, now, milliseconds: 5000);
    }
  }

  void _nextGroup(int now) {
    _group++;
    _left = 0;
    _right = 0;
    _rightSide = false;
    _prepare(now);
  }

  void _advanceDue(int now) {
    while (!paused && _deadline != null && now >= _deadline!) {
      final boundary = _deadline!;
      switch (_moment) {
        case GuideMoment.prepare:
          _startPhase(boundary);
        case GuideMoment.motion:
          _advanceMotion(boundary);
        case GuideMoment.hold:
          _left = settings.target;
          _set(GuideMoment.exit, boundary);
        case GuideMoment.rest:
          _nextGroup(boundary);
        default:
          return;
      }
    }
  }

  void _advanceMotion(int now) {
    _phase++;
    if (_phase < guide.phases.length) {
      _startPhase(now);
      return;
    }
    _phase = 0;
    if (_rightSide) {
      _right++;
    } else {
      _left++;
    }
    if (completedInSide < settings.target) {
      _startPhase(now);
    } else if (exercise.perSide && !_rightSide) {
      _set(GuideMoment.swap, now);
    } else {
      _set(GuideMoment.confirm, now);
    }
  }

  void _startPhase(int now) => _set(
        GuideMoment.motion,
        now,
        milliseconds:
            (guide.phases[_phase].seconds * 1000 / settings.speed).round(),
      );

  void _set(GuideMoment moment, int now, {int? milliseconds}) {
    _moment = moment;
    _length = milliseconds;
    _deadline = milliseconds == null ? null : now + milliseconds;
    _pausedRemaining = null;
    _transition++;
  }

  void _publish({bool startPaused = false}) {
    if (startPaused) _pausedRemaining = _length;
    _speak();
    notifyListeners();
  }

  void _speak() {
    if (_muted || paused) return;
    if (_moment == GuideMoment.hold && settings.target == 1) {
      onCue?.call(GuideVoice.steady);
      return;
    }
    final voice = phase?.voice ??
        switch (_moment) {
          GuideMoment.prepare =>
            _group > 1 && !_rightSide ? GuideVoice.nextSet : GuideVoice.ready,
          GuideMoment.swap => GuideVoice.switchSide,
          GuideMoment.confirm => GuideVoice.confirm,
          GuideMoment.rest =>
            settings.restSeconds < 3 ? GuideVoice.shortRest : GuideVoice.rest,
          GuideMoment.done => GuideVoice.done,
          _ => GuideVoice.ready,
        };
    onCue?.call(
        _moment == GuideMoment.motion ? voice.forRep(completedInSide) : voice);
  }
}
