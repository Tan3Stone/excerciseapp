import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog.dart';
import 'guide_art.dart';
import 'guided_controller.dart';
import 'l10n.dart';
import 'movement_guide.dart';
import 'settings.dart';
import 'theme.dart';
import 'training_log.dart';

void openGuidedWorkout(
    BuildContext context, Exercise exercise, TrainingLog log) {
  final guide = guideFor(exercise);
  if (guide == null) return;
  Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) =>
          GuidedWorkoutPage(exercise: exercise, guide: guide, log: log),
    ),
  );
}

class GuidedWorkoutPage extends StatefulWidget {
  const GuidedWorkoutPage({
    super.key,
    required this.exercise,
    required this.guide,
    required this.log,
    this.milliseconds,
  });

  final Exercise exercise;
  final MovementGuide guide;
  final TrainingLog log;
  final int Function()? milliseconds;

  @override
  State<GuidedWorkoutPage> createState() => _GuidedWorkoutPageState();
}

class _GuidedWorkoutPageState extends State<GuidedWorkoutPage>
    with WidgetsBindingObserver {
  static const _platform = MethodChannel('liuya/guide');

  final _setupForm = GlobalKey<FormState>();
  late final TextEditingController _groups;
  late final TextEditingController _target;
  late final TextEditingController _rest;
  late double _speed;
  GuidedWorkout? _workout;
  Timer? _ticker;
  Timer? _previewTimer;
  GuideCoach _coach = GuideCoach.warm;
  bool _coachSelected = false;
  int? _sessionId;
  bool _starting = false;
  bool _saving = false;
  bool _pauseAfterWrite = false;
  bool _closing = false;
  bool _foreground = true;
  String? _startError;

  bool get _isHold => widget.exercise.measure == Measure.seconds;
  AppSettings? get _prefs => SettingsScope.maybeOf(context);
  bool get _voiceEnabled => _prefs?.voiceEnabled ?? true;
  bool get _keepScreenOn => _prefs?.keepScreenOn ?? false;

  @override
  void initState() {
    super.initState();
    final prefs = _prefs;
    final prior = widget.log.lastGuideSettings(widget.exercise);
    _groups = TextEditingController(
        text: '${prior?.groups ?? prefs?.defaultGroups ?? 2}');
    _target =
        TextEditingController(text: '${prior?.target ?? (_isHold ? 15 : 8)}');
    _rest = TextEditingController(
        text: '${prior?.restSeconds ?? prefs?.defaultRestSeconds ?? 60}');
    _speed = prior?.speed ?? prefs?.defaultSpeed ?? 1;
    _coach = prefs?.coach ?? GuideCoach.warm;
    WidgetsBinding.instance.addObserver(this);
    _foreground = WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    unawaited(_restoreCoach());
  }

  Future<void> _restoreCoach() async {
    String? name;
    try {
      name = await _platform.invokeMethod<String>('getCoach');
    } on MissingPluginException {
      return;
    } on PlatformException {
      // The default voice also works without saved preferences.
    }
    if (!mounted || _coachSelected || _starting || _workout != null) return;
    setState(
        () => _coach = GuideCoach.values.asNameMap()[name] ?? _coach);
    _prepareClips();
  }

  void _prepareClips() {
    final voices = {
      GuideVoice.ready,
      GuideVoice.confirm,
      GuideVoice.done,
      GuideVoice.rest,
      GuideVoice.shortRest,
      GuideVoice.nextSet,
      if (_isHold) GuideVoice.steady,
      if (widget.exercise.perSide) GuideVoice.switchSide,
      for (final phase in widget.guide.phases) ...[
        phase.voice,
        phase.voice.forRep(1),
      ],
    };
    _send('prepare', voices.map(_coach.clip).toList());
  }

  void _chooseCoach(GuideCoach coach) {
    _stopPreview();
    setState(() {
      _coachSelected = true;
      _coach = coach;
    });
    _send('setCoach', coach.name);
    final prefs = _prefs;
    if (prefs != null) prefs.update(() => prefs.coach = coach);
    _prepareClips();
  }

  void _stopPreview() {
    if (_previewTimer == null) return;
    _previewTimer!.cancel();
    _send('stop');
    setState(() => _previewTimer = null);
  }

  void _preview() {
    if (_previewTimer != null) return _stopPreview();
    if (!_foreground || _starting || !_voiceEnabled) return;
    _coachSelected = true;
    var index = 0;
    void playNext() {
      if (index == widget.guide.phases.length) return _stopPreview();
      final phase = widget.guide.phases[index++];
      _send('play', _coach.clip(phase.voice));
      final ms = _isHold
          ? (phase.voice == GuideVoice.enter ? 4000 : 2400)
          : (phase.seconds * 1000 / _speed).round();
      _previewTimer = Timer(Duration(milliseconds: ms), playNext);
    }

    setState(playNext);
  }

  void _awake() => _send('awake', _foreground && _keepScreenOn);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) {
      _stopPreview();
      if (_starting || _saving) _pauseAfterWrite = true;
    }
    final workout = _workout;
    if (workout == null || workout.moment == GuideMoment.done) return;
    if (!_foreground) workout.pause();
    _awake();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _previewTimer?.cancel();
    _workout?.dispose();
    _groups.dispose();
    _target.dispose();
    _rest.dispose();
    _send('stop');
    _send('awake', false);
    super.dispose();
  }

  void _send(String method, [Object? arguments]) {
    unawaited(_platform.invokeMethod<void>(method, arguments).then<void>(
      (_) {},
      onError: (Object error) {
        if (error is! MissingPluginException && error is! PlatformException) {
          throw error;
        }
      },
    ));
  }

  Future<void> _start() async {
    if (_starting || !_setupForm.currentState!.validate()) return;
    _stopPreview();
    _prepareClips();
    FocusManager.instance.primaryFocus?.unfocus();
    final settings = GuideSettings(
      groups: int.parse(_groups.text.trim()),
      target: int.parse(_target.text.trim()),
      restSeconds: int.parse(_rest.text.trim()),
      speed: _isHold ? 1 : _speed,
    );
    setState(() {
      _starting = true;
      _pauseAfterWrite = !_foreground;
      _startError = null;
    });
    try {
      final sessionId = await widget.log.startGuide(widget.exercise, settings);
      if (!mounted) return;
      final workout = GuidedWorkout(
        exercise: widget.exercise,
        guide: widget.guide,
        settings: settings,
        milliseconds: widget.milliseconds,
        onCue: (voice) {
          if (_foreground && _voiceEnabled) _send('play', _coach.clip(voice));
        },
        onSilence: () => _send('stop'),
      );
      setState(() {
        _sessionId = sessionId;
        _workout = workout;
        _starting = false;
      });
      _awake();
      workout.start(startPaused: _pauseAfterWrite);
      _ticker = Timer.periodic(
          const Duration(milliseconds: 70), (_) => workout.tick());
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _starting = false;
        _startError = L.of(context).startError;
      });
    }
  }

  Future<void> _confirm(SetValues? values) async {
    final workout = _workout!;
    if (_saving || workout.moment != GuideMoment.confirm) return;
    setState(() {
      _saving = true;
      _pauseAfterWrite = !_foreground;
    });
    try {
      if (values != null) {
        await widget.log.confirmGuideSet(
          sessionId: _sessionId!,
          groupNumber: workout.group,
          exercise: widget.exercise,
          values: values,
        );
      }
      if (!mounted) return;
      workout.confirmSet(saved: values != null, startPaused: _pauseAfterWrite);
      if (workout.moment == GuideMoment.done) {
        _ticker?.cancel();
        _send('awake', false);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _leave() async {
    if (_closing || _saving) return;
    final workout = _workout;
    if (workout == null || workout.moment == GuideMoment.done) {
      Navigator.of(context).pop();
      return;
    }
    _closing = true;
    workout.pause();
    final l = L.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.leaveTitle),
        content: Text(l.leaveContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.returnToWorkout),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.endWorkout),
          ),
        ],
      ),
    );
    _closing = false;
    if (mounted && leave == true) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final workout = _workout;
    if (workout == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.setupTitle)),
        body: _buildSetup(context),
        bottomNavigationBar: _GuideActions(
          label: _starting ? l.preparing : l.start,
          onAction: _starting ? null : _start,
        ),
      );
    }
    return ListenableBuilder(
      listenable: workout,
      builder: (context, _) => PopScope(
        canPop: workout.moment == GuideMoment.done,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) unawaited(_leave());
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(widget.exercise.localizedName(l)),
            leading: BackButton(onPressed: _leave),
            actions: [
              if (workout.moment != GuideMoment.done)
                IconButton(
                  onPressed: workout.toggleMute,
                  tooltip: workout.muted ? l.restoreVoice : l.mute,
                  icon: Icon(
                      workout.muted
                          ? Icons.volume_off_outlined
                          : Icons.volume_up_outlined,
                      semanticLabel: workout.muted ? l.restoreVoice : l.mute),
                ),
              const SizedBox(width: 7),
            ],
          ),
          body: _buildWorkout(context, workout),
          bottomNavigationBar: _controls(workout),
        ),
      ),
    );
  }

  Widget _buildSetup(BuildContext context) {
    final l = L.of(context);
    return ScreenWidth(
        child: Form(
          key: _setupForm,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            children: [
              Text(widget.exercise.localizedKind(l),
                  style: const TextStyle(color: muted)),
              const SizedBox(height: 5),
              Text(widget.exercise.localizedName(l),
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: GuidePoseView(exercise: widget.exercise, pose: 0),
              ),
              const SizedBox(height: 17),
              SurfaceCard(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                            child: Text(l.voiceSection,
                                style:
                                    Theme.of(context).textTheme.titleMedium)),
                        TextButton.icon(
                          onPressed: _starting || !_voiceEnabled ? null : _preview,
                          icon: Icon(_previewTimer == null
                              ? Icons.volume_up_outlined
                              : Icons.stop_rounded),
                          label: Text(
                              _previewTimer == null ? l.preview : l.stopPreview),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final coach in GuideCoach.values)
                          ChoiceChip(
                            label: Text(l.text(coach.label)),
                            selected: _coach == coach,
                            onSelected:
                                _starting ? null : (_) => _chooseCoach(coach),
                          ),
                      ],
                    ),
                    if (!_voiceEnabled) ...[
                      const SizedBox(height: 6),
                      Text(l.voiceCuesSubtitle,
                          style: const TextStyle(color: muted, fontSize: 12)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child:                           _SetupInput(
                                _groups, l.groupsField, l.groupUnit, 1, 99)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SetupInput(
                            _target,
                            _isHold
                                ? l.perSetDuration
                                : widget.exercise.perSide
                                    ? l.perSideReps
                                    : l.perSetReps,
                            widget.exercise.measure.localizedLabel(l),
                            1,
                            _isHold ? 3600 : 999,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _SetupInput(_rest, l.restBetweenSets, l.secondsUnit, 0, 3600),
                    if (!_isHold) ...[
                      const SizedBox(height: 16),
                      Text(l.pace,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 7,
                        children: [
                          for (final (label, speed) in [
                            (l.slowPace, 0.8),
                            (l.normalPace, 1.0),
                            (l.fastPace, 1.2),
                          ])
                            ChoiceChip(
                              label: Text(label),
                              selected: _speed == speed,
                              onSelected: (_) {
                                _stopPreview();
                                setState(() => _speed = speed);
                              },
                            ),
                        ],
                      ),
                      Text(
                        l.cycleSeconds(widget.guide.cycleSeconds / _speed),
                        style: const TextStyle(color: muted),
                      ),
                    ],
                  ],
                ),
              ),
              if (_startError case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(error,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                ),
            ],
          ),
        ),
      );
  }

  Widget _buildWorkout(BuildContext context, GuidedWorkout workout) {
    final l = L.of(context);
    if (workout.moment == GuideMoment.confirm) {
      return _ConfirmGroup(
        key: ValueKey(workout.group),
        exercise: widget.exercise,
        group: workout.group,
        proposed: workout.proposedValues,
        saving: _saving,
        onConfirm: _confirm,
      );
    }
    final phase = workout.phase;
    final isRest = workout.moment == GuideMoment.rest;
    final swapping = workout.moment == GuideMoment.swap;
    final done = workout.moment == GuideMoment.done;
    final String title = l.text(phase?.title ??
        switch (workout.moment) {
          GuideMoment.prepare => l.preparePosition,
          GuideMoment.swap => l.switchToRight,
          GuideMoment.rest => l.restBetweenSets,
          GuideMoment.done => l.workoutDone,
          _ => l.prepareShort,
        });
    final remaining = workout.remainingMs;
    final groupLabel = l.groupProgress(workout.group, workout.settings.groups);
    return ScreenWidth(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 9, 20, 24),
        children: [
          if (!done)
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(groupLabel,
                    style: const TextStyle(
                        color: muted, fontWeight: FontWeight.w700)),
                if (swapping)
                  Text(l.leftGuided(workout.completedInSide),
                      style: const TextStyle(color: muted))
                else if (widget.exercise.perSide && !isRest)
                  Text(workout.rightSide ? l.rightSide : l.leftSideText,
                      style: const TextStyle(
                          color: pine, fontWeight: FontWeight.w700)),
                if (!workout.isHoldingExercise && !isRest && !swapping)
                  Text(
                      l.guidedReps(
                          workout.completedInSide, workout.settings.target),
                      style: const TextStyle(color: muted)),
              ],
            ),
          const SizedBox(height: 12),
          _TimerPanel(
            title: workout.paused ? l.paused : title,
            subtitle: workout.paused
                ? title
                : (phase == null ? null : l.text(phase.breath.label)),
            remaining: remaining,
            progress: workout.progress,
          ),
          const SizedBox(height: 14),
          if (isRest || done)
            SurfaceCard(
              child: Text(
                done
                    ? l.savedGroups(workout.confirmed)
                    : l.nextGroup(workout.group + 1),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Semantics(
                image: true,
                label: l.text(widget.guide.poses[phase?.pose ?? 0]),
                child: GuidePoseView(
                  exercise: widget.exercise,
                  pose: phase?.pose ?? 0,
                  fromPose: workout.fromPose,
                  rightSide: workout.rightSide || swapping,
                ),
              ),
            ),
            const SizedBox(height: 13),
            Text(
                l.text(phase?.cue ??
                    (swapping ? l.switchCue : widget.guide.poses.first)),
                style: Theme.of(context).textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }

  Widget? _controls(GuidedWorkout workout) {
    final l = L.of(context);
    return switch (workout.moment) {
      GuideMoment.confirm => null,
      GuideMoment.position => _GuideActions(
          label: l.readyButton,
          onAction: workout.startHold,
          alternate: l.endSetEarly,
          onAlternate: workout.endSet,
        ),
      GuideMoment.exit =>
        _GuideActions(label: l.exitedPose, onAction: workout.finishExit),
      GuideMoment.swap => _GuideActions(
          label: l.startRight,
          onAction: workout.startOtherSide,
          alternate: l.endSetEarly,
          onAlternate: workout.endSet,
        ),
      GuideMoment.rest => _GuideActions(
          label: l.skipRest,
          onAction: workout.skipRest,
          alternate: workout.paused ? l.resumeRest : l.pauseRest,
          onAlternate: workout.paused ? workout.resume : workout.pause,
        ),
      GuideMoment.done => _GuideActions(label: l.doneButton, onAction: _leave),
      _ => _GuideActions(
          label: workout.paused ? l.resume : l.pause,
          onAction: workout.paused ? workout.resume : workout.pause,
          alternate: workout.canSwitchEarly ? l.switchSideEarly : l.endSetEarly,
          onAlternate: workout.canSwitchEarly
              ? workout.finishLeftSide
              : workout.endSet,
        ),
    };
  }
}

class _SetupInput extends StatelessWidget {
  const _SetupInput(
      this.controller, this.label, this.unit, this.minimum, this.maximum);

  final TextEditingController controller;
  final String label;
  final String unit;
  final int minimum;
  final int maximum;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        maxLength: 4,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
            labelText: label, suffixText: unit, counterText: ''),
        validator: (input) {
          final value = int.tryParse(input ?? '');
          if (value == null || value < minimum || value > maximum) {
            return L.of(context).inputRange(minimum, maximum);
          }
          return null;
        },
      );
}

class _TimerPanel extends StatelessWidget {
  const _TimerPanel(
      {required this.title, this.subtitle, this.remaining, this.progress});

  final String title;
  final String? subtitle;
  final int? remaining;
  final double? progress;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration:
            BoxDecoration(color: pine, borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 15, 18, 17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(color: card)),
                        if (subtitle case final text?)
                          Text(text,
                              style: const TextStyle(
                                  color: lime,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  if (remaining case final ms?)
                    Text(
                      L.of(context).remaining(ms),
                      style: const TextStyle(
                        color: lime,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
              if (progress case final amount?) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: amount,
                    minHeight: 5,
                    color: lime,
                    backgroundColor: const Color(0xFF4F6C5D),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

class _ConfirmGroup extends StatefulWidget {
  const _ConfirmGroup({
    super.key,
    required this.exercise,
    required this.group,
    required this.proposed,
    required this.saving,
    required this.onConfirm,
  });

  final Exercise exercise;
  final int group;
  final SetValues proposed;
  final bool saving;
  final Future<void> Function(SetValues?) onConfirm;

  @override
  State<_ConfirmGroup> createState() => _ConfirmGroupState();
}

class _ConfirmGroupState extends State<_ConfirmGroup> {
  late final _quantity =
      TextEditingController(text: '${widget.proposed.total ?? 0}');
  late final _left =
      TextEditingController(text: widget.proposed.left?.toString() ?? '');
  late final _right =
      TextEditingController(text: widget.proposed.right?.toString() ?? '');
  String? _error;

  @override
  void dispose() {
    _quantity.dispose();
    _left.dispose();
    _right.dispose();
    super.dispose();
  }

  Future<void> _save({bool skip = false}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    int? positive(TextEditingController input) {
      final value = int.tryParse(input.text);
      return value != null && value > 0 ? value : null;
    }

    final values = widget.exercise.perSide
        ? SetValues.sides(left: positive(_left), right: positive(_right))
        : SetValues.single(positive(_quantity) ?? 0);
    if (!skip && !values.fits(widget.exercise)) {
      setState(() => _error = L.of(context).confirmError);
      return;
    }
    try {
      await widget.onConfirm(skip ? null : values);
    } catch (_) {
      if (mounted) setState(() => _error = L.of(context).saveError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return ScreenWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text(l.setLabel(widget.group),
                style: const TextStyle(color: muted)),
            const SizedBox(height: 4),
            Text(l.actualCompleted,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            SurfaceCard(
              child: Column(
                children: [
                  if (widget.exercise.perSide) ...[
                    _input(_left, l.left),
                    const SizedBox(height: 12),
                    _input(_right, l.right),
                  ] else
                    _input(
                        _quantity,
                        widget.exercise.measure == Measure.seconds
                            ? l.holdDuration
                            : l.completedReps),
                  if (_error case final error?)
                    Padding(
                      padding: const EdgeInsets.only(top: 9),
                      child: Text(error,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 19),
            FilledButton(
              onPressed: widget.saving ? null : _save,
              child: Text(widget.saving ? l.saving : l.confirmSet),
            ),
            TextButton(
              onPressed: widget.saving ? null : () => _save(skip: true),
              child: Text(l.skipSet),
            ),
          ],
        ),
      );
  }

  Widget _input(TextEditingController controller, String label) => TextField(
        enabled: !widget.saving,
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: 4,
        decoration: InputDecoration(
          labelText: label,
          suffixText: widget.exercise.measure.localizedLabel(L.of(context)),
          counterText: '',
        ),
      );
}

class _GuideActions extends StatelessWidget {
  const _GuideActions(
      {required this.label, this.onAction, this.alternate, this.onAlternate});

  final String label;
  final VoidCallback? onAction;
  final String? alternate;
  final VoidCallback? onAlternate;

  @override
  Widget build(BuildContext context) => Material(
        color: card,
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Row(
                children: [
                  if (alternate case final caption?) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onAlternate,
                        style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 50)),
                        child: Text(caption, textAlign: TextAlign.center),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: onAction,
                      child: Text(label, textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
