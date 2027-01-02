import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog.dart';
import 'guide_art.dart';
import 'guided_controller.dart';
import 'movement_guide.dart';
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
  bool _closing = false;
  bool _lastAwake = false;
  bool _lastKeepAlive = false;
  bool _lastKeepCpuAwake = false;
  String? _startError;

  bool get _isHold => widget.exercise.measure == Measure.seconds;

  @override
  void initState() {
    super.initState();
    final prior = widget.log.lastGuideSettings(widget.exercise);
    _groups = TextEditingController(text: '${prior?.groups ?? 2}');
    _target =
        TextEditingController(text: '${prior?.target ?? (_isHold ? 15 : 8)}');
    _rest = TextEditingController(text: '${prior?.restSeconds ?? 60}');
    _speed = prior?.speed ?? 1;
    WidgetsBinding.instance.addObserver(this);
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
        () => _coach = GuideCoach.values.asNameMap()[name] ?? GuideCoach.warm);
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
    if (_starting) return;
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

  void _syncKeepAlive({bool forceDisable = false}) {
    final workout = _workout;
    final active = !forceDisable &&
        workout != null &&
        workout.moment != GuideMoment.done &&
        !workout.paused;
    final keepCpuAwake = active && workout.hasTimer;
    if (forceDisable || active != _lastAwake) {
      _lastAwake = active;
      _send('awake', active);
    }
    if (forceDisable ||
        active != _lastKeepAlive ||
        keepCpuAwake != _lastKeepCpuAwake) {
      _lastKeepAlive = active;
      _lastKeepCpuAwake = keepCpuAwake;
      _send('keepAlive', {
        'active': active,
        'keepCpuAwake': keepCpuAwake,
        'title': widget.exercise.name,
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _stopPreview();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _previewTimer?.cancel();
    _workout?.removeListener(_syncKeepAlive);
    _workout?.dispose();
    _groups.dispose();
    _target.dispose();
    _rest.dispose();
    _send('stop');
    _syncKeepAlive(forceDisable: true);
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
        onCue: (voice) => _send('play', _coach.clip(voice)),
        onSilence: () => _send('stop'),
      );
      workout.addListener(_syncKeepAlive);
      setState(() {
        _sessionId = sessionId;
        _workout = workout;
        _starting = false;
      });
      workout.start();
      _syncKeepAlive();
      _ticker = Timer.periodic(
          const Duration(milliseconds: 70), (_) => workout.tick());
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _starting = false;
        _startError = '未能开启跟练，请重试。';
      });
    }
  }

  Future<void> _confirm(SetValues? values) async {
    final workout = _workout!;
    if (_saving || workout.moment != GuideMoment.confirm) return;
    setState(() => _saving = true);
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
      workout.confirmSet(saved: values != null);
      if (workout.moment == GuideMoment.done) {
        _ticker?.cancel();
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
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('结束这次跟练？'),
        content: const Text('已确认的训练组会保留在训练记录里。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('返回跟练'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('结束跟练'),
          ),
        ],
      ),
    );
    _closing = false;
    if (mounted && leave == true) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final workout = _workout;
    if (workout == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('跟练准备')),
        body: _buildSetup(context),
        bottomNavigationBar: _GuideActions(
          label: _starting ? '正在准备…' : '开始',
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
            title: Text(widget.exercise.name),
            leading: BackButton(onPressed: _leave),
            actions: [
              if (workout.moment != GuideMoment.done)
                IconButton(
                  onPressed: workout.toggleMute,
                  tooltip: workout.muted ? '恢复语音' : '静音',
                  icon: Icon(
                      workout.muted
                          ? Icons.volume_off_outlined
                          : Icons.volume_up_outlined,
                      semanticLabel: workout.muted ? '恢复语音' : '静音'),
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

  Widget _buildSetup(BuildContext context) => ScreenWidth(
        child: Form(
          key: _setupForm,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            children: [
              Text(widget.exercise.kind, style: const TextStyle(color: muted)),
              const SizedBox(height: 5),
              Text(widget.exercise.name,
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
                            child: Text('跟练语音',
                                style:
                                    Theme.of(context).textTheme.titleMedium)),
                        TextButton.icon(
                          onPressed: _starting ? null : _preview,
                          icon: Icon(_previewTimer == null
                              ? Icons.volume_up_outlined
                              : Icons.stop_rounded),
                          label: Text(_previewTimer == null ? '试听口令' : '停止试听'),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final coach in GuideCoach.values)
                          ChoiceChip(
                            label: Text(coach.label),
                            selected: _coach == coach,
                            onSelected:
                                _starting ? null : (_) => _chooseCoach(coach),
                          ),
                      ],
                    ),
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
                        Expanded(child: _SetupInput(_groups, '组数', '组', 1, 99)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SetupInput(
                            _target,
                            _isHold
                                ? '每组时长'
                                : widget.exercise.perSide
                                    ? '每侧次数'
                                    : '每组次数',
                            widget.exercise.measure.label,
                            1,
                            _isHold ? 3600 : 999,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _SetupInput(_rest, '组间休息', '秒', 0, 3600),
                    if (!_isHold) ...[
                      const SizedBox(height: 16),
                      Text('跟练速度',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 7,
                        children: [
                          for (final (label, speed) in const [
                            ('慢 0.8×', 0.8),
                            ('标准 1.0×', 1.0),
                            ('快 1.2×', 1.2),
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
                        '每次约 ${_decimal(widget.guide.cycleSeconds / _speed)} 秒',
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

  Widget _buildWorkout(BuildContext context, GuidedWorkout workout) {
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
    final String title = phase?.title ??
        switch (workout.moment) {
          GuideMoment.prepare => '准备就位',
          GuideMoment.swap => '换到右侧',
          GuideMoment.rest => '组间休息',
          GuideMoment.done => '跟练结束',
          _ => '准备',
        };
    final remaining = workout.remainingMs;
    final groupLabel = '第 ${workout.group} / ${workout.settings.groups} 组';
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
                  Text('左侧已引导 ${workout.completedInSide} 次',
                      style: const TextStyle(color: muted))
                else if (widget.exercise.perSide && !isRest)
                  Text(workout.rightSide ? '右侧' : '左侧',
                      style: const TextStyle(
                          color: pine, fontWeight: FontWeight.w700)),
                if (!workout.isHoldingExercise && !isRest && !swapping)
                  Text(
                      '已引导 ${workout.completedInSide} / ${workout.settings.target} 次',
                      style: const TextStyle(color: muted)),
              ],
            ),
          const SizedBox(height: 12),
          _TimerPanel(
            title: workout.paused ? '已暂停' : title,
            subtitle: workout.paused ? title : phase?.breath.label,
            remaining: remaining,
            progress: workout.progress,
          ),
          const SizedBox(height: 14),
          if (isRest || done)
            SurfaceCard(
              child: Text(
                done
                    ? '已保存 ${workout.confirmed} 组训练'
                    : '下一组为第 ${workout.group + 1} 组',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Semantics(
                image: true,
                label: widget.guide.poses[phase?.pose ?? 0],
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
                phase?.cue ??
                    (swapping ? '换好支撑侧，再开始右侧。' : widget.guide.poses.first),
                style: Theme.of(context).textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }

  Widget? _controls(GuidedWorkout workout) => switch (workout.moment) {
        GuideMoment.confirm => null,
        GuideMoment.position => _GuideActions(
            label: '已就位',
            onAction: workout.startHold,
            alternate: '提前结束本组',
            onAlternate: workout.endSet,
          ),
        GuideMoment.exit =>
          _GuideActions(label: '已退出姿势', onAction: workout.finishExit),
        GuideMoment.swap => _GuideActions(
            label: '开始右侧',
            onAction: workout.startOtherSide,
            alternate: '提前结束本组',
            onAlternate: workout.endSet,
          ),
        GuideMoment.rest => _GuideActions(
            label: '跳过休息',
            onAction: workout.skipRest,
            alternate: workout.paused ? '继续休息' : '暂停休息',
            onAlternate: workout.paused ? workout.resume : workout.pause,
          ),
        GuideMoment.done => _GuideActions(label: '完成', onAction: _leave),
        _ => _GuideActions(
            label: workout.paused ? '继续' : '暂停',
            onAction: workout.paused ? workout.resume : workout.pause,
            alternate: workout.canSwitchEarly ? '提前换侧' : '提前结束本组',
            onAlternate: workout.canSwitchEarly
                ? workout.finishLeftSide
                : workout.endSet,
          ),
      };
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
            return '输入 $minimum–$maximum';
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
                      '${ms <= 3000 ? (ms / 100).ceil() / 10 : (ms / 1000).ceil()} 秒',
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
      setState(() => _error = '请填写完成量，或跳过本组。');
      return;
    }
    try {
      await widget.onConfirm(skip ? null : values);
    } catch (_) {
      if (mounted) setState(() => _error = '未能保存本组，请重试。');
    }
  }

  @override
  Widget build(BuildContext context) => ScreenWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text('第 ${widget.group} 组', style: const TextStyle(color: muted)),
            const SizedBox(height: 4),
            Text('实际完成', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            SurfaceCard(
              child: Column(
                children: [
                  if (widget.exercise.perSide) ...[
                    _input(_left, '左侧'),
                    const SizedBox(height: 12),
                    _input(_right, '右侧'),
                  ] else
                    _input(
                        _quantity,
                        widget.exercise.measure == Measure.seconds
                            ? '保持时长'
                            : '完成次数'),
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
              child: Text(widget.saving ? '正在保存…' : '确认本组'),
            ),
            TextButton(
              onPressed: widget.saving ? null : () => _save(skip: true),
              child: const Text('跳过本组'),
            ),
          ],
        ),
      );

  Widget _input(TextEditingController controller, String label) => TextField(
        enabled: !widget.saving,
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: 4,
        decoration: InputDecoration(
          labelText: label,
          suffixText: widget.exercise.measure.label,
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

String _decimal(double value) =>
    value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
