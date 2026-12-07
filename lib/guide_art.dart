import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'catalog.dart';
import 'theme.dart';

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
}

class _PosePainter extends CustomPainter {
  const _PosePainter(this.pose, this.from, this.mirror);

  final _Pose pose;
  final Offset? from;
  final bool mirror;

  static const _chart = Color(0xFFF4F1E7);
  static const _outline = Color(0xFF233F33);
  static const _skin = Color(0xFFB4C0A8);
  static const _backSkin = Color(0xFF819384);
  static const _kit = Color(0xFF355848);
  static const _backKit = Color(0xFF607C6B);
  static const _accent = Color(0xFF66822F);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _chart);
    final scale = math.min(size.width / 360, size.height / 244);
    canvas.save();
    canvas.translate(
      (size.width - 360 * scale) / 2,
      (size.height - 244 * scale) / 2,
    );
    canvas.scale(scale);
    if (mirror) {
      canvas.translate(360, 0);
      canvas.scale(-1, 1);
    }

    _line(canvas, const Offset(28, 220), const Offset(332, 220),
        const Color(0xFFA0AC9B), 1.3);
    for (final prop in pose.props) {
      _drawProp(canvas, prop);
    }
    for (final support in pose.supports) {
      canvas.drawCircle(support, 9, Paint()..color = lime);
      canvas.drawCircle(
        support,
        8,
        Paint()
          ..color = _accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    if (pose.partner case final partner?) _drawPerson(canvas, partner);
    _drawPerson(canvas, pose);
    if (from case final origin?) _drawArrow(canvas, origin, pose.focus);
    canvas.restore();
  }

  void _drawProp(Canvas canvas, _Prop prop) {
    final a = prop.area;
    final soft = Paint()..color = const Color(0xFFDEE4D7);
    final dark = Paint()..color = const Color(0xFF839789);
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
        canvas.drawOval(a, soft);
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
              ..color = const Color(0xFFAEBFAE)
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
        canvas.drawPath(floor, Paint()..color = const Color(0xFFE9EBDD));
        _line(canvas, farLeft, farRight, dark.color, 1);
    }
  }

  void _drawPerson(Canvas canvas, _Pose pose) {
    final shoulders = pose.front ? const Offset(18, 0) : const Offset(5, 4);
    final hips = pose.front ? const Offset(10, 0) : const Offset(4, 3);
    final nearShoulder = pose.shoulder + shoulders;
    final farShoulder = pose.shoulder - shoulders;
    final nearHip = pose.hip + hips;
    final farHip = pose.hip - hips;
    final farArm = pose.farArm ?? _behind(pose.arm);
    final farLeg = pose.farLeg ?? _behind(pose.leg);

    _drawLeg(canvas, farHip, farLeg, true);
    _drawArm(canvas, farShoulder, farArm, true);
    _drawLeg(canvas, nearHip, pose.leg, false);

    final up = _unit(pose.shoulder - pose.hip);
    final across = Offset(-up.dy, up.dx);
    final upper = pose.shoulder + up * 5;
    final hem = pose.hip - up * 10;
    final breadth = pose.front ? 22.0 : 15.5;
    final lowerBreadth = pose.front ? 15.0 : 13.5;
    final waist =
        Offset.lerp(pose.shoulder, pose.hip, .72)! + Offset(0, -pose.arch);
    final waistBreadth = lowerBreadth - 3;
    final shoulderEdge = across * breadth;
    final waistEdge = across * waistBreadth;
    final hemEdge = across * lowerBreadth;
    final seam = across * (breadth - 4);
    final collar = upper - seam;
    final silhouette = Path()..moveTo(collar.dx, collar.dy);
    _curve(silhouette, upper - shoulderEdge, pose.shoulder - shoulderEdge);
    _curve(silhouette, waist - waistEdge, hem - hemEdge);
    silhouette.lineTo((hem + hemEdge).dx, (hem + hemEdge).dy);
    _curve(silhouette, waist + waistEdge, pose.shoulder + shoulderEdge);
    _curve(silhouette, upper + shoulderEdge, upper + seam);
    _curve(silhouette, upper + up * 2, collar);
    canvas.drawPath(silhouette..close(), Paint()..color = _kit);
    _line(canvas, hem - across * 11, hem + across * 11, _outline, 3);
    _line(canvas, upper + across * 7, upper + across * 13,
        const Color(0xFFB6C7AB), 2);
    _drawHead(canvas, pose, up);
    _drawArm(canvas, nearShoulder, pose.arm, false);
  }

  _Limb _behind(_Limb limb) => _Limb(
        limb.joint + const Offset(-5, -5),
        limb.contact + const Offset(-7, -4),
        tip: limb.tip,
      );

  void _drawArm(Canvas canvas, Offset start, _Limb limb, bool far) {
    final skin = far ? _backSkin : _skin;
    final sleeve = far ? _backKit : pine;
    final cuff = Offset.lerp(start, limb.joint, .47)!;
    _segment(canvas, start, limb.joint, skin, far ? 6 : 7, far ? 4 : 5);
    _segment(canvas, limb.joint, limb.contact, skin, far ? 5 : 5.5, 3.5);
    _segment(canvas, start, cuff, sleeve, far ? 8 : 9, far ? 6.5 : 7);
    _line(canvas, limb.contact, limb.contact + (limb.tip ?? const Offset(3, 3)),
        skin, 8);
    if (far) return;
    final armDirection = _unit(limb.joint - start);
    final trim = Offset(-armDirection.dy, armDirection.dx);
    final stitch = cuff - armDirection * 2;
    _line(canvas, stitch - trim * 4, stitch + trim * 4, const Color(0xFFCBD5B7),
        1.4);
  }

  void _drawLeg(Canvas canvas, Offset start, _Limb limb, bool far) {
    final kit = far ? _backKit : _kit;
    final skin = far ? _backSkin : _skin;
    final cuff = Offset.lerp(start, limb.joint, .68)!;
    _segment(canvas, start, limb.joint, skin, far ? 9 : 11, far ? 6 : 7);
    _segment(canvas, limb.joint, limb.contact, skin, far ? 6.5 : 7.5, 4);
    _segment(canvas, start, cuff, kit, far ? 10 : 12, far ? 8 : 9);
    final toe = limb.contact + (limb.tip ?? const Offset(12, 4));
    _line(canvas, limb.contact, toe, far ? _backKit : _outline, 10);
    _line(canvas, limb.contact + const Offset(2, 4), toe + const Offset(2, 4),
        const Color(0xFFD9E0CA), 2);
  }

  void _drawHead(Canvas canvas, _Pose pose, Offset up) {
    final head = pose.head ?? pose.shoulder + up * 21;
    _line(canvas, pose.shoulder, Offset.lerp(pose.shoulder, head, .75)!, _skin,
        10);
    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(math.atan2(up.dy, up.dx) + math.pi / 2);
    canvas.scale(pose.facing.toDouble(), 1);
    final face = Path()
      ..moveTo(-10, 2)
      ..cubicTo(-14, -12, -6, -17, 3, -15)
      ..quadraticBezierTo(11, -14, 11, -4);
    if (pose.front) {
      face.quadraticBezierTo(13, 6, 6, 10);
    } else {
      face.lineTo(14, 1);
      face.quadraticBezierTo(10, 4, 9, 8);
    }
    face.quadraticBezierTo(5, 13, -2, 10);
    face.quadraticBezierTo(-9, 8, -10, 2);
    canvas.drawPath(face, Paint()..color = _skin);
    final hair = Path()
      ..moveTo(-10, 5)
      ..quadraticBezierTo(-16, -6, -10, -13)
      ..quadraticBezierTo(2, -21, 10, -12)
      ..lineTo(11, -7)
      ..quadraticBezierTo(3, -13, -5, -6)
      ..lineTo(-7, 3)
      ..close();
    canvas.drawPath(hair, Paint()..color = _outline);
    canvas.drawCircle(const Offset(6.5, -2.6), 1.15, Paint()..color = _outline);
    if (pose.front) {
      canvas.drawCircle(
          const Offset(-4.5, -2.6), 1.15, Paint()..color = _outline);
    }
    canvas.restore();
  }

  void _drawArrow(Canvas canvas, Offset origin, Offset target) {
    final delta = target - origin;
    if (delta.distance < 8) return;
    final direction = _unit(delta);
    final perpendicular = Offset(-direction.dy, direction.dx);
    final offset = perpendicular * (perpendicular.dx < 0 ? 37 : -37);
    final center = Offset(
      (target.dx + offset.dx).clamp(35, 325).toDouble(),
      (target.dy + offset.dy).clamp(33, 204).toDouble(),
    );
    final start = center - direction * 18;
    final end = center + direction * 12;
    _line(canvas, start, end, _chart, 10);
    _line(canvas, start, end, _accent, 4.5);
    final head = end - direction * 9;
    _line(canvas, head - perpendicular * 7, end, _accent, 4.5);
    _line(canvas, head + perpendicular * 7, end, _accent, 4.5);
  }

  static Offset _unit(Offset direction) =>
      direction == Offset.zero ? Offset.zero : direction / direction.distance;

  static void _curve(Path path, Offset control, Offset end) =>
      path.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);

  static void _segment(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color,
    double startRadius,
    double endRadius,
  ) {
    final axis = _unit(end - start);
    final across = Offset(-axis.dy, axis.dx);
    final leading = across * startRadius;
    final trailing = across * endRadius;
    final top = start + leading;
    final bottom = end - trailing;
    final shape = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo((end + trailing).dx, (end + trailing).dy);
    _curve(shape, end + axis * endRadius * 1.45, bottom);
    shape.lineTo((start - leading).dx, (start - leading).dy);
    _curve(shape, start - axis * startRadius * 1.45, top);
    canvas.drawPath(shape..close(), Paint()..color = color);
  }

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
      oldDelegate.mirror != mirror;
}
