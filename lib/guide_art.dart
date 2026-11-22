import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'catalog.dart';
import 'theme.dart';

part 'guide_poses.dart';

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

  static int poseCountFor(Exercise exercise) => _scenes(exercise).length;

  @override
  Widget build(BuildContext context) {
    final frames = _scenes(exercise);
    final from = fromPose;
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

enum _Equipment { mat, wall, platform, rail, bar, ball, towel }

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
    _drawPerson(canvas);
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
    }
  }

  void _drawPerson(Canvas canvas) {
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
    final waist = pose.hip - up * 10;
    final breadth = pose.front ? 22.0 : 15.5;
    final lowerBreadth = pose.front ? 15.0 : 13.5;
    final upperCurve = pose.shoulder + Offset(0, -pose.arch);
    final silhouette = Path()
      ..moveTo((upper - across * breadth).dx, (upper - across * breadth).dy)
      ..quadraticBezierTo(
        (upperCurve - across * (breadth + 4)).dx,
        (upperCurve - across * (breadth + 4)).dy,
        (waist - across * lowerBreadth).dx,
        (waist - across * lowerBreadth).dy,
      )
      ..lineTo((waist + across * lowerBreadth).dx,
          (waist + across * lowerBreadth).dy)
      ..quadraticBezierTo(
        (upperCurve + across * (breadth + 3)).dx,
        (upperCurve + across * (breadth + 3)).dy,
        (upper + across * breadth).dx,
        (upper + across * breadth).dy,
      )
      ..close();
    canvas.drawPath(silhouette, Paint()..color = _kit);
    _line(canvas, waist - across * 11, waist + across * 11, _outline, 3);
    _line(canvas, upper + across * 7, upper + across * 13,
        const Color(0xFFB6C7AB), 2);
    _drawHead(canvas, up);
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
    _line(canvas, start, limb.joint, skin, far ? 11 : 12.5);
    _line(canvas, limb.joint, limb.contact, skin, far ? 8.5 : 9.5);
    _line(canvas, start, cuff, sleeve, far ? 15 : 16.5);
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
    final cuff = Offset.lerp(start, limb.joint, .68)!;
    _line(canvas, start, limb.joint, far ? _backSkin : _skin, far ? 16 : 18);
    _line(canvas, limb.joint, limb.contact, far ? _backSkin : _skin,
        far ? 11 : 13);
    _line(canvas, start, cuff, kit, far ? 19 : 22);
    final toe = limb.contact + (limb.tip ?? const Offset(12, 4));
    _line(canvas, limb.contact, toe, far ? _backKit : _outline, 10);
    _line(canvas, limb.contact + const Offset(2, 4), toe + const Offset(2, 4),
        const Color(0xFFD9E0CA), 2);
  }

  void _drawHead(Canvas canvas, Offset up) {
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
    final offset = perpendicular * (perpendicular.dx < 0 ? 27 : -27);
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

  static Offset _unit(Offset direction) => direction / direction.distance;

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
