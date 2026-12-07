import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'catalog.dart';

part 'guide_anatomy.dart';
part 'guide_poses.dart';
part 'variant_poses.dart';

class GuidePoseView extends StatelessWidget {
  const GuidePoseView({
    super.key,
    required this.exercise,
    required this.pose,
    this.fromPose,
    this.rightSide = false,
  });

  final Exercise exercise;
  final int pose;
  final int? fromPose;
  final bool rightSide;

  static List<String> variantCaptionsFor(Exercise exercise) => [
        for (final (caption, _)
            in _variantArt[exercise.id] ?? const <_VariantFrame>[])
          caption,
      ];

  static int poseCountFor(Exercise exercise) => exercise.step == null
      ? _variantArt[exercise.id]?.length ?? 0
      : _scenes(exercise).length;

  @override
  Widget build(BuildContext context) {
    final from = fromPose;
    final frames = exercise.step == null
        ? _variantArt[exercise.id]!.map((frame) => frame.$2).toList()
        : _scenes(exercise);
    return AspectRatio(
      aspectRatio: 1.48,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _PosePainter(
            frames[pose],
            from == null || from == pose ? null : frames[from].focus,
            rightSide,
            _musclesFor(exercise),
            _viewportFor(frames),
          ),
        ),
      ),
    );
  }
}

class _Limb {
  const _Limb(this.joint, this.contact, {this.tip});

  final Offset joint;
  final Offset contact;
  final Offset? tip;
}

enum _Equipment {
  mat,
  wall,
  platform,
  rail,
  bar,
  ball,
  towel,
  bench,
  declineBench,
  parallelBars,
  stairs,
  car,
  beam,
  floor,
}

class _Prop {
  const _Prop(this.type, this.area);

  final _Equipment type;
  final Rect area;
}

class _Pose {
  const _Pose({
    required this.shoulder,
    required this.hip,
    required this.arm,
    required this.leg,
    this.farArm,
    this.farLeg,
    this.head,
    this.attention,
    this.arch = 0,
    this.supports = const [],
    this.props = const [],
    this.facing = 1,
    this.front = false,
    this.partner,
  });

  final Offset shoulder;
  final Offset hip;
  final _Limb arm;
  final _Limb leg;
  final _Limb? farArm;
  final _Limb? farLeg;
  final Offset? head;
  final Offset? attention;
  final double arch;
  final List<Offset> supports;
  final List<_Prop> props;
  final int facing;
  final bool front;
  final _Pose? partner;

  Offset get focus => attention ?? shoulder;

  Rect get drawingBounds {
    final down = hip - shoulder;
    final headCenter = head ??
        (down == Offset.zero ? shoulder : shoulder - down / down.distance * 23);
    var bounds = Rect.fromPoints(shoulder, hip);
    for (final limb in [arm, leg, farArm, farLeg].whereType<_Limb>()) {
      bounds =
          bounds.expandToInclude(Rect.fromPoints(limb.joint, limb.contact));
      bounds = bounds.expandToInclude(Rect.fromPoints(
          limb.contact, limb.contact + (limb.tip ?? const Offset(12, 4))));
    }
    bounds = bounds
        .inflate(15)
        .expandToInclude(Rect.fromCircle(center: headCenter, radius: 17));
    for (final prop in props) {
      bounds = bounds.expandToInclude(prop.area.inflate(4));
    }
    if (partner case final other?) {
      bounds = bounds.expandToInclude(other.drawingBounds);
    }
    return bounds;
  }
}

// All frames of a movement share one crop so changes in posture stay comparable.
Rect _viewportFor(List<_Pose> poses) {
  final bounds = poses
      .map((pose) => pose.drawingBounds)
      .reduce((first, second) => first.expandToInclude(second));
  const aspect = 1.48;
  final width = math.max(
      258.0, math.max(bounds.width + 28, (bounds.height + 18) * aspect));
  return Rect.fromCenter(
      center: bounds.center, width: width, height: width / aspect);
}

class _PosePainter extends CustomPainter {
  const _PosePainter(
      this.pose, this.from, this.mirror, this.muscles, this.viewport);

  final _Pose pose;
  final Offset? from;
  final bool mirror;
  final Set<_Muscle> muscles;
  final Rect viewport;

  static const _chart = Color(0xFFFCFCFB);
  static const _outline = Color(0xFF29292C);
  static const _ground = Color(0xFFD1D0CF);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _chart);
    final scale =
        math.min(size.width / viewport.width, size.height / viewport.height);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-viewport.center.dx, -viewport.center.dy);
    if (mirror) {
      canvas.translate(viewport.left + viewport.right, 0);
      canvas.scale(-1, 1);
    }

    _line(
      canvas,
      Offset(math.max(28, viewport.left + 12), 220),
      Offset(math.min(332, viewport.right - 12), 220),
      _ground,
      1.1,
    );
    for (final prop in pose.props) {
      _drawProp(canvas, prop);
    }
    for (final support in pose.supports) {
      canvas.drawOval(Rect.fromCenter(center: support, width: 23, height: 5),
          Paint()..color = const Color(0x22000000));
    }
    if (pose.partner case final partner?) {
      const _AnatomyFigure({}).draw(canvas, partner);
    }
    _AnatomyFigure(muscles).draw(canvas, pose);
    if (from case final origin?) _drawArrow(canvas, origin, pose.focus);
    canvas.restore();
  }

  void _drawProp(Canvas canvas, _Prop prop) {
    final a = prop.area;
    final soft = Paint()..color = const Color(0xFFECECEB);
    final dark = Paint()..color = const Color(0xFF68686C);
    switch (prop.type) {
      case _Equipment.mat:
        canvas.drawRRect(
            RRect.fromRectAndRadius(a, const Radius.circular(3)), soft);
        _line(canvas, a.bottomLeft, a.bottomRight, dark.color, 1.4);
      case _Equipment.wall:
        canvas.drawRect(a, soft);
        final edge = a.center.dx < 180 ? a.right : a.left;
        _line(
            canvas, Offset(edge, a.top), Offset(edge, a.bottom), dark.color, 2);
        for (double y = a.top + 13; y < a.bottom - 4; y += 13) {
          final inside = a.center.dx < 180 ? edge - 10 : edge + 10;
          _line(canvas, Offset(edge, y), Offset(inside, y + 5), dark.color, 1);
        }
      case _Equipment.platform:
        canvas.drawRRect(
            RRect.fromRectAndRadius(a, const Radius.circular(4)), soft);
        canvas.drawRRect(
          RRect.fromRectAndRadius(a, const Radius.circular(4)),
          Paint()
            ..color = dark.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        _line(canvas, a.topLeft + const Offset(4, 1),
            a.topRight + const Offset(-4, 1), _outline, 4);
      case _Equipment.rail:
        _line(canvas, a.topCenter, a.bottomCenter, dark.color, 7);
        _line(canvas, a.topCenter + const Offset(-3, 0),
            a.bottomCenter + const Offset(-3, 0), soft.color, 2);
      case _Equipment.bar:
        _line(canvas, a.topLeft, a.bottomLeft, dark.color, 4);
        _line(canvas, a.topRight, a.bottomRight, dark.color, 4);
        _line(canvas, a.topLeft, a.topRight, _outline, 5);
      case _Equipment.ball:
        canvas.drawOval(
          a,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-.35, -.45),
              radius: .83,
              colors: [Color(0xFFE7E7E7), Color(0xFF3F3F42)],
            ).createShader(a),
        );
        canvas.drawOval(
          a,
          Paint()
            ..color = dark.color
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke,
        );
        canvas.drawArc(
            a.deflate(3),
            0.45,
            math.pi * 1.15,
            false,
            Paint()
              ..color = const Color(0xFF5F5F63)
              ..strokeWidth = 1.4
              ..style = PaintingStyle.stroke);
      case _Equipment.towel:
        canvas.drawRRect(
            RRect.fromRectAndRadius(a, const Radius.circular(3)), dark);
        _line(canvas, a.topCenter, a.bottomCenter, soft.color, 1.6);
      case _Equipment.bench:
      case _Equipment.declineBench:
        final left = prop.type == _Equipment.bench ? a.topLeft : a.bottomLeft;
        final right = a.topRight;
        final inset = Offset.lerp(left, right, .12)!;
        _line(canvas, inset, Offset(inset.dx, 218), dark.color, 5);
        _line(canvas, right - const Offset(12, 0), Offset(right.dx - 12, 218),
            dark.color, 5);
        _line(canvas, left, right, _outline, 7);
      case _Equipment.parallelBars:
        for (final offset in [const Offset(-11, -10), Offset.zero]) {
          final left = a.topLeft + offset;
          final right = a.topRight + offset;
          for (final post in [left, right]) {
            _line(canvas, post, Offset(post.dx, 219), dark.color, 5);
          }
          _line(canvas, left, right, _outline, 6);
        }
      case _Equipment.stairs:
        const steps = 5;
        final path = Path()..moveTo(a.left, a.bottom);
        for (var i = 0; i < steps; i++) {
          final x = a.left + a.width * i / steps;
          final y = a.bottom - a.height * (i + 1) / steps;
          path
            ..lineTo(x, y)
            ..lineTo(x + a.width / steps, y);
        }
        path
          ..lineTo(a.right, a.bottom)
          ..close();
        canvas.drawPath(path, soft);
        canvas.drawPath(
          path,
          Paint()
            ..color = dark.color
            ..strokeWidth = 1.6
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke,
        );
      case _Equipment.car:
        final body = Path()
          ..moveTo(a.left, a.center.dy)
          ..lineTo(a.left + a.width * .19, a.center.dy - 5)
          ..lineTo(a.left + a.width * .45, a.top)
          ..lineTo(a.right - 2, a.top)
          ..lineTo(a.right, a.bottom - 12)
          ..lineTo(a.left, a.bottom - 12)
          ..close();
        canvas.drawPath(body, soft);
        canvas.drawPath(
          body,
          Paint()
            ..color = dark.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        final window = Path()
          ..moveTo(a.left + a.width * .32, a.center.dy - 5)
          ..lineTo(a.left + a.width * .49, a.top + 6)
          ..lineTo(a.right - 8, a.top + 6)
          ..lineTo(a.right - 8, a.center.dy - 5)
          ..close();
        canvas.drawPath(window, dark);
        final wheel = Offset(a.left + a.width * .33, a.bottom - 13);
        canvas.drawCircle(wheel, 13, Paint()..color = _outline);
        canvas.drawCircle(wheel, 5, soft);
      case _Equipment.beam:
        canvas.drawRRect(
            RRect.fromRectAndRadius(a, const Radius.circular(3)), soft);
        _line(canvas, a.bottomLeft, a.bottomRight, _outline, 4);
      case _Equipment.floor:
        final inset = Offset(a.width * .13, 0);
        final farLeft = a.topLeft + inset;
        final farRight = a.topRight - inset;
        final floor = Path()
          ..moveTo(farLeft.dx, farLeft.dy)
          ..lineTo(farRight.dx, farRight.dy)
          ..lineTo(a.right, a.bottom)
          ..lineTo(a.left, a.bottom)
          ..close();
        canvas.drawPath(floor, Paint()..color = const Color(0xFFF2F1F0));
        _line(canvas, farLeft, farRight, _ground, 1);
    }
  }

  void _drawArrow(Canvas canvas, Offset origin, Offset target) {
    final delta = target - origin;
    if (delta.distance < 8) return;
    final direction = _unit(delta);
    final perpendicular = Offset(-direction.dy, direction.dx);
    final offset = perpendicular * (perpendicular.dx < 0 ? 37 : -37);
    final center = Offset(
      (target.dx + offset.dx)
          .clamp(viewport.left + 22, viewport.right - 22)
          .toDouble(),
      (target.dy + offset.dy)
          .clamp(viewport.top + 22, viewport.bottom - 22)
          .toDouble(),
    );
    final start = center - direction * 18;
    final end = center + direction * 12;
    _line(canvas, start, end, _chart, 7);
    _line(canvas, start, end, _outline, 2.6);
    final head = end - direction * 9;
    _line(canvas, head - perpendicular * 5, end, _outline, 2.6);
    _line(canvas, head + perpendicular * 5, end, _outline, 2.6);
  }

  static Offset _unit(Offset direction) =>
      direction == Offset.zero ? Offset.zero : direction / direction.distance;

  static void _line(
      Canvas canvas, Offset from, Offset to, Color color, double width) {
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PosePainter oldDelegate) =>
      oldDelegate.pose != pose ||
      oldDelegate.from != from ||
      oldDelegate.mirror != mirror ||
      oldDelegate.muscles != muscles ||
      oldDelegate.viewport != viewport;
}
