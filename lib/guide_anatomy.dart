part of 'guide_art.dart';

enum _Muscle {
  chest,
  deltoid,
  triceps,
  biceps,
  forearm,
  lats,
  spinalErectors,
  abdominals,
  obliques,
  glutes,
  hipAbductors,
  quadriceps,
  hamstrings,
  calves,
}

Set<_Muscle> _musclesFor(Exercise exercise) => switch (exercise.id) {
      'military-push' || 'marion-push' || 'isometric-press' => const {
          _Muscle.deltoid,
          _Muscle.triceps
        },
      'elbow-lever' => const {
          _Muscle.deltoid,
          _Muscle.forearm,
          _Muscle.abdominals,
        },
      'incline-tiger-bend' || 'handstand-tiger-bend' => const {
          _Muscle.triceps,
          _Muscle.deltoid
        },
      'plyo-jump' ||
      'uphill-sprint' ||
      'car-push' ||
      'fireman-sprint' =>
        const {_Muscle.glutes, _Muscle.quadriceps, _Muscle.calves},
      'sissy-squat' => const {_Muscle.quadriceps},
      'sentinel-pull' => const {_Muscle.lats, _Muscle.biceps, _Muscle.triceps},
      'supine-elbow-pull' || 'bar-pull' => const {
          _Muscle.lats,
          _Muscle.deltoid
        },
      'sit-up' ||
      'janda-sit-up' ||
      'decline-sit-up' ||
      'roman-chair-sit-up' =>
        const {_Muscle.abdominals},
      'russian-twist' || 'twisting-sit-up' || 'ball-drill' => const {
          _Muscle.obliques,
          _Muscle.abdominals
        },
      'twisting-leg-raise' => const {
          _Muscle.obliques,
          _Muscle.abdominals,
          _Muscle.quadriceps
        },
      'side-leg-raise' => const {_Muscle.hipAbductors},
      'l-sit' => const {
          _Muscle.abdominals,
          _Muscle.quadriceps,
          _Muscle.triceps
        },
      'bridge-01' || 'prone-leg-raise' => const {
          _Muscle.glutes,
          _Muscle.hamstrings
        },
      'back-handspring' => const {
          _Muscle.glutes,
          _Muscle.quadriceps,
          _Muscle.deltoid
        },
      'windmill' => const {_Muscle.deltoid},
      'handstand-02' => const {
          _Muscle.deltoid,
          _Muscle.forearm,
          _Muscle.abdominals
        },
      'handstand-walk' => const {
          _Muscle.deltoid,
          _Muscle.triceps,
          _Muscle.abdominals
        },
      _ => switch (exercise.family) {
          ExerciseFamily.push => const {
              _Muscle.chest,
              _Muscle.deltoid,
              _Muscle.triceps
            },
          ExerciseFamily.squat => const {_Muscle.quadriceps, _Muscle.glutes},
          ExerciseFamily.pull => const {_Muscle.lats, _Muscle.biceps},
          ExerciseFamily.leg => const {_Muscle.abdominals, _Muscle.quadriceps},
          ExerciseFamily.bridge => const {
              _Muscle.spinalErectors,
              _Muscle.glutes
            },
          ExerciseFamily.handstand => const {_Muscle.deltoid, _Muscle.triceps},
        },
    };

/// Draws the same anatomical figure over each existing pose and its joint anchors.
class _AnatomyFigure {
  const _AnatomyFigure(this.muscles);

  final Set<_Muscle> muscles;

  static const _outline = Color(0xFF555459);
  static const _pencil = Color(0xFF828184);
  static const _brightTissue = Color(0xFFF4F4F3);
  static const _deepTissue = Color(0xFF89898D);

  void draw(Canvas canvas, _Pose pose) {
    final shoulders = pose.front ? const Offset(17, 0) : const Offset(5, 4);
    final hips = pose.front ? const Offset(10, 0) : const Offset(4, 3);
    final down = pose.hip - pose.shoulder;
    final front = Offset(down.dy, -down.dx) * pose.facing.toDouble();

    _leg(canvas, pose.hip - hips, pose.farLeg ?? _behind(pose.leg), front,
        far: true);
    _arm(canvas, pose.shoulder - shoulders, pose.farArm ?? _behind(pose.arm),
        front,
        far: true);
    _leg(canvas, pose.hip + hips, pose.leg, front);
    _torso(canvas, pose);
    _head(canvas, pose);
    _arm(canvas, pose.shoulder + shoulders, pose.arm, front);
  }

  static _Limb _behind(_Limb limb) => _Limb(
        limb.joint + const Offset(-6, -6),
        limb.contact + const Offset(-9, -5),
        tip: limb.tip,
      );

  void _torso(Canvas canvas, _Pose pose) {
    final length = (pose.hip - pose.shoulder).distance;
    if (length < 1) return;
    final bend = (pose.arch / 3).clamp(0.0, 7.0);
    _withAxis(canvas, pose.shoulder, pose.hip, () {
      final shape = pose.front
          ? _frontTorso
          : (Path()
            ..moveTo(-6, -10)
            ..cubicTo(-9, -4, -18, -2, -19, 11)
            ..cubicTo(-20, 26, -16 - bend, 39, -14 - bend, 55)
            ..cubicTo(-12 - bend, 69, -12, 75, -16, 84)
            ..cubicTo(-22, 96, -16, 108, -7, 108)
            ..cubicTo(3, 109, 12, 110, 14, 99)
            ..cubicTo(17, 91, 10, 77, 13, 65)
            ..cubicTo(16, 53, 19, 42, 21, 29)
            ..cubicTo(24, 13, 16, 3, 9, -2)
            ..quadraticBezierTo(7, -9, 6, -11)
            ..close());
      _skin(canvas, shape);
      canvas.save();
      canvas.clipPath(shape);
      if (pose.front) {
        for (final sign in [-1.0, 1.0]) {
          canvas.save();
          canvas.scale(sign, 1);
          _frontTorsoMuscles(canvas);
          canvas.restore();
        }
      } else {
        _sideTorsoMuscles(canvas, bend);
      }
      canvas.restore();
    }, width: pose.front ? 1.16 : 1, sign: pose.facing.toDouble());
  }

  static final _frontTorso = Path()
    ..moveTo(-6, -11)
    ..cubicTo(-9, -4, -20, -5, -22, 8)
    ..cubicTo(-23, 28, -14, 52, -13, 69)
    ..cubicTo(-12, 81, -18, 92, -15, 102)
    ..cubicTo(-12, 113, -1, 109, 0, 113)
    ..cubicTo(4, 111, 12, 112, 15, 102)
    ..cubicTo(18, 92, 12, 81, 13, 69)
    ..cubicTo(14, 52, 23, 28, 22, 8)
    ..cubicTo(20, -5, 9, -4, 6, -11)
    ..close();

  void _frontTorsoMuscles(Canvas canvas) {
    _fascicle(
        canvas, const Offset(21, 19), const Offset(11, 72), 5.7, _Muscle.lats);
    _panel(
      canvas,
      Path()
        ..moveTo(2, 9)
        ..cubicTo(7, 7, 14, 4, 20, 12)
        ..cubicTo(22, 21, 16, 34, 3, 35)
        ..quadraticBezierTo(0, 27, 2, 9)
        ..close(),
      _Muscle.chest,
    );
    _ribs(canvas, const Offset(13, 37), const Offset(6, 49));
    for (final y in [36.0, 49.0, 62.0]) {
      _fascicle(
          canvas, Offset(4, y), Offset(5, y + 15), 3.6, _Muscle.abdominals);
    }
    _fascicle(canvas, const Offset(13, 50), const Offset(8, 88), 5.1,
        _Muscle.obliques);
    _fascicle(canvas, const Offset(8, 92), const Offset(10, 112), 5.9,
        _Muscle.hipAbductors);
    _ink(
        canvas,
        Path()
          ..moveTo(1, 9)
          ..quadraticBezierTo(7, 2, 13, 2));
    _sliver(canvas, const Offset(3, 17), const Offset(16, 12));
    _sliver(canvas, const Offset(4, 25), const Offset(18, 19));
    _sliver(canvas, const Offset(4, 30), const Offset(15, 27));
  }

  void _sideTorsoMuscles(Canvas canvas, double bend) {
    _fascicle(
        canvas, const Offset(-7, 2), Offset(-10 - bend, 61), 6.2, _Muscle.lats);
    _fascicle(canvas, Offset(-14 - bend, 23), const Offset(-11, 94), 4.7,
        _Muscle.spinalErectors);
    _panel(
      canvas,
      Path()
        ..moveTo(9, 5)
        ..cubicTo(20, 7, 23, 19, 21, 28)
        ..cubicTo(17, 37, 6, 39, 1, 32)
        ..cubicTo(1, 19, 5, 10, 9, 5)
        ..close(),
      _Muscle.chest,
    );
    _ribs(canvas, const Offset(5, 36), const Offset(-2, 47));
    for (final (x, y) in [(16.0, 35.0), (15.0, 49.0), (13.0, 63.0)]) {
      _fascicle(
          canvas, Offset(x, y), Offset(x - 2, y + 16), 3.9, _Muscle.abdominals);
    }
    _fascicle(
        canvas, const Offset(4, 43), const Offset(9, 90), 7, _Muscle.obliques);
    _panel(
      canvas,
      Path()
        ..moveTo(-12, 81)
        ..cubicTo(-6, 80, 1, 87, 1, 96)
        ..cubicTo(-1, 109, -11, 112, -16, 105)
        ..cubicTo(-20, 97, -17, 85, -12, 81)
        ..close(),
      _Muscle.glutes,
    );
    _fascicle(canvas, const Offset(1, 84), const Offset(3, 110), 5.2,
        _Muscle.hipAbductors);
    _ink(
        canvas,
        Path()
          ..moveTo(4, 2)
          ..quadraticBezierTo(10, 3, 14, 9));
    _ink(
        canvas,
        Path()
          ..moveTo(-13, 13)
          ..quadraticBezierTo(-4, 13, -4, 26));
    _sliver(canvas, const Offset(9, 13), const Offset(18, 21));
    _sliver(canvas, const Offset(8, 21), const Offset(16, 29));
    _sliver(canvas, const Offset(-15, 95), const Offset(-4, 101));
  }

  void _ribs(Canvas canvas, Offset start, Offset end) {
    for (final shift in [0.0, 5.5, 11.0]) {
      final offset = Offset(0, shift);
      _sliver(canvas, start + offset, end + offset);
    }
  }

  void _arm(Canvas canvas, Offset shoulder, _Limb arm, Offset front,
      {bool far = false}) {
    final bend = arm.contact - arm.joint;
    final side = _anterior(arm.joint - shoulder, bend, front);
    _withAxis(canvas, shoulder, arm.joint, () {
      _skin(canvas, _upperArm, far: far);
      _fascicle(canvas, const Offset(-3.9, 23), const Offset(-1.4, 92), 4.6,
          _Muscle.triceps,
          far: far);
      _fascicle(canvas, const Offset(4.1, 29), const Offset(1.9, 87), 4.4,
          _Muscle.biceps,
          far: far);
      _panel(
        canvas,
        Path()
          ..moveTo(-7, 7)
          ..cubicTo(-8, -10, 1, -13, 6, -5)
          ..cubicTo(13, 8, 7, 32, 1, 48)
          ..cubicTo(-1, 34, -6, 25, -7, 7)
          ..close(),
        _Muscle.deltoid,
        far: far,
      );
      _sliver(canvas, const Offset(-3.5, 7), const Offset(0, 32));
      _sliver(canvas, const Offset(3, 5), const Offset(2, 28));
      _sliver(canvas, const Offset(-3, 94), const Offset(3, 99));
    }, sign: side, width: far ? .92 : 1);
    _withAxis(canvas, arm.joint, arm.contact, () {
      _skin(canvas, _forearm, far: far);
      _fascicle(
          canvas, const Offset(3, 8), const Offset(1, 90), 3.6, _Muscle.forearm,
          far: far);
      _fascicle(canvas, const Offset(-2.8, 5), const Offset(-1, 94), 2.6, null,
          far: far);
      _sliver(canvas, const Offset(-2, 80), const Offset(-1, 103));
    }, sign: side, width: far ? .88 : 1);
    _hand(canvas, arm, far);
  }

  static final _upperArm = Path()
    ..moveTo(-3, -11)
    ..cubicTo(-9, -9, -11, 7, -9, 28)
    ..cubicTo(-8, 48, -7, 72, -5, 92)
    ..quadraticBezierTo(-4, 105, 0, 107)
    ..quadraticBezierTo(5, 106, 5, 94)
    ..cubicTo(6, 79, 9, 57, 9, 38)
    ..cubicTo(11, 20, 10, 4, 5, -6)
    ..quadraticBezierTo(1, -13, -3, -11)
    ..close();

  static final _forearm = Path()
    ..moveTo(-3, -7)
    ..cubicTo(-7, -4, -7, 15, -6, 32)
    ..cubicTo(-5, 57, -3.5, 81, -3, 100)
    ..quadraticBezierTo(0, 109, 3, 100)
    ..cubicTo(4, 72, 7, 42, 7, 21)
    ..quadraticBezierTo(7, -8, -3, -7)
    ..close();

  void _leg(Canvas canvas, Offset hip, _Limb leg, Offset front,
      {bool far = false}) {
    final side = _anterior(leg.joint - hip, leg.joint - leg.contact, front);
    _withAxis(canvas, hip, leg.joint, () {
      _skin(canvas, _thigh, far: far);
      _fascicle(canvas, const Offset(-5, 9), const Offset(-3, 91), 6.2,
          _Muscle.hamstrings,
          far: far);
      _fascicle(canvas, const Offset(5, 7), const Offset(2, 94), 7.5,
          _Muscle.quadriceps,
          far: far);
      _fascicle(canvas, const Offset(8, 21), const Offset(4, 92), 4.1,
          _Muscle.quadriceps,
          far: far);
      _fascicle(canvas, const Offset(-9, 2), const Offset(-6, 35), 3.5,
          _Muscle.hipAbductors,
          far: far);
      _panel(
        canvas,
        Path()
          ..moveTo(-9, -6)
          ..cubicTo(-4, -12, 5, -12, 10, -6)
          ..quadraticBezierTo(14, 4, 13, 22)
          ..cubicTo(5, 29, -4, 29, -13, 22)
          ..quadraticBezierTo(-14, 7, -9, -6)
          ..close(),
        null,
        far: far,
        garment: true,
      );
    }, sign: side, width: far ? .91 : 1);
    _withAxis(canvas, leg.joint, leg.contact, () {
      _skin(canvas, _shin, far: far);
      _fascicle(canvas, const Offset(-4, 7), const Offset(-2, 84), 5.2,
          _Muscle.calves,
          far: far);
      _fascicle(canvas, const Offset(2.3, 12), const Offset(1.7, 91), 2.9, null,
          far: far);
      _ink(
          canvas,
          Path()
            ..moveTo(3, 1)
            ..quadraticBezierTo(0, 13, 4, 22));
      _sliver(canvas, const Offset(3, 66), const Offset(2, 99));
    }, sign: side, width: far ? .9 : 1);
    _shoe(canvas, leg, far);
  }

  static final _thigh = Path()
    ..moveTo(-7, -8)
    ..cubicTo(-16, -1, -15, 21, -13, 39)
    ..cubicTo(-12, 57, -8, 76, -7, 94)
    ..quadraticBezierTo(-5, 105, 0, 107)
    ..quadraticBezierTo(5, 108, 7, 94)
    ..cubicTo(8, 75, 13, 54, 13, 34)
    ..cubicTo(15, 11, 14, -1, 7, -8)
    ..quadraticBezierTo(0, -13, -7, -8)
    ..close();

  static final _shin = Path()
    ..moveTo(-3, -7)
    ..cubicTo(-9, 0, -10, 20, -10, 35)
    ..cubicTo(-8, 56, -5, 74, -3, 100)
    ..quadraticBezierTo(0, 106, 4, 100)
    ..cubicTo(4, 72, 7, 51, 7, 32)
    ..cubicTo(7, 19, 6, 8, 6, -3)
    ..quadraticBezierTo(2, -10, -3, -7)
    ..close();

  void _hand(Canvas canvas, _Limb arm, bool far) {
    final end = arm.contact + (arm.tip ?? const Offset(6, 4));
    _withAxis(canvas, arm.contact, end, () {
      _skin(canvas, _handShape, far: far);
      _sliver(canvas, const Offset(-1.1, 35), const Offset(-1.1, 98));
      _sliver(canvas, const Offset(1.3, 39), const Offset(1.1, 102));
    }, width: far ? .85 : 1);
  }

  static final _handShape = Path()
    ..moveTo(-2, -28)
    ..quadraticBezierTo(-4.9, -7, -4, 24)
    ..lineTo(-3, 87)
    ..quadraticBezierTo(-2.5, 120, -.6, 108)
    ..quadraticBezierTo(1.4, 128, 2.5, 100)
    ..lineTo(3.7, 48)
    ..quadraticBezierTo(6, 37, 3.3, 11)
    ..lineTo(2.3, -27)
    ..close();

  void _shoe(Canvas canvas, _Limb leg, bool far) {
    final toe = leg.contact + (leg.tip ?? const Offset(12, 4));
    _withAxis(canvas, leg.contact, toe, () {
      _panel(canvas, _shoeShape, null, far: far, garment: true);
      _ink(
        canvas,
        Path()
          ..moveTo(3, -19)
          ..quadraticBezierTo(4.5, 26, 3.3, 110),
        color: const Color(0xFFE3E3E3),
        width: .85,
      );
      _sliver(canvas, const Offset(-3, 28), const Offset(-2, 65),
          color: const Color(0xFFBCBEC1));
    }, width: far ? .9 : 1);
  }

  static final _shoeShape = Path()
    ..moveTo(-3.5, -29)
    ..cubicTo(-6, -18, -6, 19, -4, 35)
    ..quadraticBezierTo(-3, 52, -3, 74)
    ..cubicTo(-3, 111, 1, 139, 4, 107)
    ..quadraticBezierTo(6, 45, 4, -22)
    ..quadraticBezierTo(0, -40, -3.5, -29)
    ..close();

  void _head(Canvas canvas, _Pose pose) {
    final down = pose.hip - pose.shoulder;
    if (down.distance < 1) return;
    final up = -down / down.distance;
    final center = pose.head ?? pose.shoulder + up * 23;

    _withAxis(canvas, pose.shoulder, center, () {
      _skin(
        canvas,
        Path()
          ..moveTo(-7, -7)
          ..cubicTo(-6, 20, -4, 52, -5, 83)
          ..lineTo(5, 90)
          ..cubicTo(6, 56, 5, 18, 8, -10)
          ..close(),
      );
      _sliver(canvas, const Offset(-2, 8), const Offset(2, 71));
    });
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.atan2(up.dy, up.dx) + math.pi / 2);
    canvas.scale(pose.facing.toDouble(), 1);

    final jaw = Path()
      ..moveTo(-10.5, -2)
      ..cubicTo(-13.5, -11, -7.2, -16.5, .5, -16.5)
      ..cubicTo(7.5, -16.5, 11.2, -12.5, 10.8, -6.5);
    if (pose.front) {
      jaw
        ..cubicTo(13, -.5, 9, 12, 3, 13.5)
        ..quadraticBezierTo(0, 15, -3, 13.5)
        ..cubicTo(-10, 11, -12, 4.5, -10.5, -2);
    } else {
      jaw
        ..lineTo(14, -.5)
        ..quadraticBezierTo(15.4, 2.1, 11, 2.8)
        ..quadraticBezierTo(10.1, 5.3, 11.3, 6.2)
        ..quadraticBezierTo(8.8, 7.5, 10.2, 9.5)
        ..cubicTo(9.6, 13.6, 3, 14.8, -2, 10)
        ..quadraticBezierTo(-9.5, 8, -10.5, -2);
    }
    _skin(canvas, jaw..close());
    _panel(
      canvas,
      Path()
        ..moveTo(-10, 1)
        ..cubicTo(-16, -9.5, -7, -18.5, 2, -17)
        ..quadraticBezierTo(11, -18, 11.3, -8)
        ..quadraticBezierTo(5, -11.5, -3, -8)
        ..quadraticBezierTo(-6.5, -5, -7, 2)
        ..close(),
      null,
    );
    _ink(
        canvas,
        Path()
          ..moveTo(4, -4.2)
          ..quadraticBezierTo(7.4, -5.9, 10, -3.9));
    _ink(
        canvas,
        Path()
          ..moveTo(-6, -1)
          ..cubicTo(-8, -6, -1.5, -6.3, -2.6, .6));
    _ink(
        canvas,
        Path()
          ..moveTo(0, 6.5)
          ..quadraticBezierTo(4.5, 8.6, 8.9, 7.6));
    if (pose.front) {
      _ink(
          canvas,
          Path()
            ..moveTo(-7, -4.3)
            ..quadraticBezierTo(-4, -6, -2, -4));
    }
    canvas.restore();
  }

  void _fascicle(
    Canvas canvas,
    Offset start,
    Offset end,
    double width,
    _Muscle? muscle, {
    bool far = false,
  }) {
    final axis = end - start;
    if (axis.distance < 1) return;
    final across = Offset(axis.dy, -axis.dx) / axis.distance * width;
    final first = start + axis * .19;
    final last = start + axis * .67;
    final a = first + across;
    final b = last + across * .69;
    final c = last - across * .83;
    final d = first - across * 1.1;
    final shape = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy)
      ..cubicTo(c.dx, c.dy, d.dx, d.dy, start.dx, start.dy)
      ..close();
    _panel(canvas, shape, muscle, far: far);
    final color = muscles.contains(muscle)
        ? const Color(0x50FFF1E8)
        : const Color(0x80FEFEFE);
    for (final spread in [-.36, .12, .43]) {
      final cross = across * spread;
      final root = start + axis * .13 + cross * .39;
      final top = first + cross;
      final bottom = last + cross * .9;
      final tip = start + axis * .87 + cross * .3;
      _ink(
        canvas,
        Path()
          ..moveTo(root.dx, root.dy)
          ..cubicTo(top.dx, top.dy, bottom.dx, bottom.dy, tip.dx, tip.dy),
        color: color,
        width: .48,
      );
    }
  }

  void _panel(Canvas canvas, Path shape, _Muscle? muscle,
      {bool far = false, bool garment = false}) {
    final marked = muscles.contains(muscle);
    final colors = marked
        ? (far
            ? const [Color(0xFF7E3536), Color(0xFFC3695F), Color(0xFF923F3D)]
            : const [Color(0xFF843332), Color(0xFFE06A57), Color(0xFFA34237)])
        : garment
            ? const [Color(0xFF444448), Color(0xFF66666B), Color(0xFF343437)]
            : (far
                ? const [
                    Color(0xFF85858A),
                    Color(0xFFBABABD),
                    Color(0xFF909095)
                  ]
                : const [
                    Color(0xFFA6A6AA),
                    Color(0xFFE8E8E7),
                    Color(0xFFA0A0A4)
                  ]);
    _wash(canvas, shape, colors);
    _ink(canvas, shape,
        color: marked ? const Color(0xFF823431) : const Color(0xFF747478),
        width: .60);
  }

  static void _skin(Canvas canvas, Path shape, {bool far = false}) {
    _wash(
      canvas,
      shape,
      far
          ? const [Color(0xFF727277), Color(0xFFCCCCCF), Color(0xFF94949A)]
          : const [_deepTissue, _brightTissue, Color(0xFFACABAE)],
    );
    _ink(canvas, shape, color: _outline, width: .95);
  }

  static void _wash(Canvas canvas, Path shape, List<Color> colors) {
    canvas.drawPath(
      shape,
      Paint()
        ..shader = LinearGradient(colors: colors, stops: const [0, .42, 1])
            .createShader(shape.getBounds()),
    );
  }

  static void _sliver(Canvas canvas, Offset start, Offset end,
      {Color color = _pencil}) {
    final mid = Offset.lerp(start, end, .48)! + const Offset(1.3, 0);
    _ink(
      canvas,
      Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy),
      color: color,
    );
  }

  static void _ink(Canvas canvas, Path path,
      {Color color = _pencil, double width = .72}) {
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  static double _anterior(Offset axis, Offset bentSide, Offset facing) {
    final normal = Offset(axis.dy, -axis.dx);
    final bend = normal.dx * bentSide.dx + normal.dy * bentSide.dy;
    if (bend.abs() > normal.distance * bentSide.distance * .18) {
      return bend < 0 ? -1 : 1;
    }
    return normal.dx * facing.dx + normal.dy * facing.dy < 0 ? -1 : 1;
  }

  // Each form is drawn with its long axis from y=0 to y=100. Its width
  // stays independent of the apparent foreshortening of the posed limb.
  static void _withAxis(
    Canvas canvas,
    Offset start,
    Offset end,
    VoidCallback paint, {
    double width = 1,
    double sign = 1,
  }) {
    final axis = end - start;
    if (axis.distance < 1) return;
    canvas.save();
    canvas.translate(start.dx, start.dy);
    canvas.rotate(math.atan2(axis.dy, axis.dx) - math.pi / 2);
    canvas.scale(width * sign, axis.distance / 100);
    paint();
    canvas.restore();
  }
}
