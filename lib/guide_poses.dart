part of 'guide_art.dart';

typedef _P = Offset;

final _art = {
  ExerciseFamily.push: List.generate(10, (index) => _pushArt(index + 1)),
  ExerciseFamily.squat: List.generate(10, (index) => _squatArt(index + 1)),
  ExerciseFamily.pull: List.generate(10, (index) => _pullArt(index + 1)),
  ExerciseFamily.leg: List.generate(10, (index) => _legArt(index + 1)),
  ExerciseFamily.bridge: List.generate(10, (index) => _bridgeArt(index + 1)),
  ExerciseFamily.handstand:
      List.generate(10, (index) => _handstandArt(index + 1)),
};

List<_Pose> _scenes(Exercise exercise) {
  final step = exercise.step;
  if (step == null) return const [];
  return _art[exercise.family]![step - 1];
}

_Limb _arm(double x, double y, double handX, double handY, {_P? tip}) =>
    _Limb(_P(x, y), _P(handX, handY), tip: tip);

_Limb _leg(double x, double y, double ankleX, double ankleY, {_P? toe}) =>
    _Limb(_P(x, y), _P(ankleX, ankleY), tip: toe);

const _mat = _Prop(_Equipment.mat, Rect.fromLTRB(59, 217, 304, 220));
const _leftWall = _Prop(_Equipment.wall, Rect.fromLTRB(57, 25, 81, 220));
const _rightWall = _Prop(_Equipment.wall, Rect.fromLTRB(253, 17, 277, 220));
const _bar = _Prop(_Equipment.bar, Rect.fromLTRB(66, 43, 284, 220));

_Prop _box(double left, double top, double right) =>
    _Prop(_Equipment.platform, Rect.fromLTRB(left, top, right, 220));

_Prop _ball(double x, double y, double radius) => _Prop(
      _Equipment.ball,
      Rect.fromCircle(center: _P(x, y), radius: radius),
    );

List<_Pose> _pushArt(int step) {
  if (step == 1) {
    return [
      for (final low in [false, true])
        _Pose(
          shoulder: low ? const _P(113, 104) : const _P(152, 105),
          hip: low ? const _P(151, 150) : const _P(176, 157),
          head: low ? const _P(102, 86) : const _P(141, 86),
          arm: _arm(low ? 117 : 121, low ? 125 : 105, 85, 104,
              tip: const _P(0, -10)),
          leg: _leg(low ? 176 : 191, 183, 208, 210, toe: const _P(-13, 5)),
          supports: const [_P(84, 102), _P(202, 218)],
          props: const [_leftWall],
          facing: -1,
        ),
    ];
  }
  if (step == 2) {
    return [
      for (final low in [false, true])
        _Pose(
          shoulder: low ? const _P(119, 125) : const _P(132, 88),
          hip: low ? const _P(183, 161) : const _P(188, 137),
          arm: _arm(low ? 144 : 129, low ? 147 : 119, 110, 149,
              tip: const _P(-11, 0)),
          leg: _leg(235, low ? 187 : 179, 274, 207, toe: const _P(1, 9)),
          supports: const [_P(109, 153), _P(272, 217)],
          props: [_box(63, 155, 132)],
          facing: -1,
        ),
    ];
  }
  return [
    for (final low in [false, true]) _groundPush(step, low),
  ];
}

_Pose _groundPush(int step, bool low) {
  final half = step == 4 || step == 8;
  final knees = step == 3;
  final narrow = step == 6;
  final oneHand = step == 8 || step == 10;
  final ball = step == 7 || step == 9;
  final lever = step == 9;
  final chest = low ? (half ? 168.0 : 181.0) : 141.0;
  final ballX = lever ? (low ? 45.0 : 58.0) : 92.0;
  final marker = half ? _ball(98, 203, 17) : null;
  final handX = oneHand || narrow ? 125.0 : 119.0;
  return _Pose(
    shoulder: _P(low ? 104 : 118, chest),
    hip: _P(knees ? 170 : 187,
        knees ? (low ? 199 : 175) : (low ? (half ? 184 : 197) : 167)),
    arm: _arm(low ? handX + (half ? 18 : 5) : 122, low ? 184 : 179, handX, 213,
        tip: const _P(-9, 1)),
    farArm: oneHand
        ? _arm(140, chest - 17, 165, chest + 2)
        : ball
            ? _arm(lever ? (low ? 76 : 79) : 109, lever ? 168 : 179, ballX, 177,
                tip: const _P(-8, 2))
            : narrow
                ? _arm(low ? 116 : 114, low ? 179 : 173, 111, 210,
                    tip: const _P(-7, 1))
                : _arm(
                    low ? (half ? 119 : 107) : 109, low ? 179 : 173, 101, 209,
                    tip: const _P(-7, 2)),
    leg: knees
        ? _leg(226, 212, 263, 194, toe: const _P(7, 6))
        : _leg(237, low ? (half ? 192 : 202) : 185, 284, 208,
            toe: const _P(3, 8)),
    farLeg: knees ? _leg(215, 209, 253, 187, toe: const _P(7, 7)) : null,
    attention: _P(105, chest),
    supports: [
      _P(handX - 5, 218),
      if (knees) const _P(225, 218) else const _P(287, 217),
      if (ball) _P(ballX, 181),
    ],
    props: [
      if (knees) _mat,
      if (marker != null) marker,
      if (ball) _ball(ballX, 200, 20),
    ],
    facing: -1,
  );
}

List<_Pose> _squatArt(int step) {
  if (step == 1) {
    return [
      for (final bent in [false, true])
        _Pose(
          shoulder: const _P(158, 203),
          hip: const _P(180, 146),
          head: const _P(139, 205),
          arm: _arm(190, 210, 182, 153, tip: const _P(0, -8)),
          farArm: _arm(174, 204, 176, 150, tip: const _P(0, -8)),
          leg: bent
              ? _leg(133, 115, 126, 161, toe: const _P(-9, 0))
              : _leg(177, 94, 176, 42, toe: const _P(-9, -4)),
          attention: bent ? const _P(126, 112) : const _P(176, 85),
          props: const [_mat],
          supports: const [_P(162, 216)],
          facing: -1,
        ),
    ];
  }
  return [
    for (final low in [false, true]) _standingSquat(step, low),
  ];
}

_Pose _standingSquat(int step, bool low) {
  final fold = step == 2;
  final rail = step == 3;
  final narrow = step == 6;
  final ball = step == 7;
  final pistol = step >= 8;
  final assisted = step == 9;
  final half = step == 4 || step == 8;
  final hip = low
      ? _P(pistol || ball ? 131 : 139, half ? 158 : 182)
      : _P(fold ? 135 : 160, fold ? 128 : 131);
  final shoulder = low
      ? _P(rail ? 172 : 182, half ? 111 : 135)
      : _P(fold ? 191 : 162, fold ? 106 : 73);
  final knee =
      low ? _P(half ? 193 : 200, half ? 158 : 170) : const _P(170, 173);
  final ankle = _P(narrow ? 175 : 168, 211);
  final arm = fold
      ? _arm(low ? 216 : 220, low ? 158 : 132, 246, 159, tip: const _P(9, 0))
      : rail
          ? _arm(low ? 202 : 207, low ? 144 : 93, 238, 114)
          : assisted && low
              ? _arm(208, 159, 232, 178, tip: const _P(9, 0))
              : _arm(low ? 214 : 200, low ? shoulder.dy + 5 : 92,
                  low ? 250 : 232, low ? shoulder.dy + 10 : 95);
  final farLeg = ball
      ? _leg(low ? 197 : 212, low ? 182 : 158, 259, 178, toe: const _P(11, -1))
      : pistol
          ? _leg(low ? 191 : 215, low ? (half ? 152 : 181) : 125,
              low ? 253 : 268, low ? 181 : 124, toe: const _P(10, -3))
          : _leg(knee.dx - (narrow ? 4 : 10), knee.dy - 6,
              ankle.dx + (narrow ? 4 : 19), 205);
  return _Pose(
    shoulder: shoulder,
    hip: hip,
    arm: arm,
    leg: _Limb(knee, ankle),
    farLeg: farLeg,
    attention: hip,
    supports: [
      const _P(174, 217),
      if (fold) const _P(249, 163),
      if (rail) const _P(241, 116),
      if (ball) const _P(263, 182),
      if (assisted && low) const _P(236, 180),
    ],
    props: [
      if (fold) _box(234, 163, 292),
      if (rail) const _Prop(_Equipment.rail, Rect.fromLTRB(234, 107, 245, 220)),
      if (ball) _ball(265, 200, 20),
      if (assisted) _box(224, 181, 253),
    ],
  );
}

List<_Pose> _pullArt(int step) {
  if (step == 1) {
    return [
      for (final raised in [false, true])
        _Pose(
          shoulder: _P(raised ? 122 : 177, 107),
          hip: _P(raised ? 154 : 186, 153),
          arm: _arm(raised ? 152 : 139, raised ? 126 : 110, 104, 102),
          farArm: _arm(raised ? 141 : 133, raised ? 116 : 99, 105, 92),
          leg: _leg(raised ? 171 : 186, 182, 190, 211, toe: const _P(-12, 4)),
          props: const [
            _Prop(_Equipment.rail, Rect.fromLTRB(96, 55, 106, 220)),
          ],
          supports: const [_P(102, 100), _P(185, 216)],
          facing: -1,
        ),
    ];
  }
  if (step == 2) {
    return [
      for (final raised in [false, true])
        _Pose(
          shoulder: _P(raised ? 125 : 114, raised ? 117 : 171),
          hip: _P(185, raised ? 158 : 188),
          arm: _arm(raised ? 153 : 119, raised ? 141 : 137, 124, 106),
          farArm: _arm(raised ? 145 : 112, raised ? 135 : 130, 108, 105),
          leg: _leg(225, raised ? 184 : 201, 271, 211, toe: const _P(4, -9)),
          props: const [
            _Prop(_Equipment.bar, Rect.fromLTRB(69, 106, 163, 220)),
          ],
          supports: const [_P(126, 106), _P(272, 216)],
        ),
    ];
  }
  return [
    for (final raised in [false, true]) _barPull(step, raised),
  ];
}

_Pose _barPull(int step, bool raised) {
  final jackknife = step == 3;
  final half = step == 4 || step == 8;
  final narrow = step == 6;
  final wrist = step == 7;
  final assisted = step == 9;
  final oneArm = step == 8 || step == 10;
  final singleSide = wrist || oneArm || assisted;
  final shoulder = _P(
      singleSide ? (raised ? 164 : 172) : 175, raised ? 49 : (half ? 94 : 111));
  final hip = shoulder + _P(singleSide ? 8 : 0, 48);
  final highHand = _P(narrow ? 182 : (singleSide ? 180 : 202), 43);
  final lowHand = _P(narrow ? 167 : 147, 43);
  final mainArm = _Limb(
    _P(raised ? (singleSide ? 205 : 217) : (half ? 211 : 194), half ? 72 : 73),
    highHand,
  );
  final freeArm = oneArm
      ? _arm(shoulder.dx - 39, shoulder.dy + 28, shoulder.dx - 22,
          shoulder.dy + 52,
          tip: const _P(5, 4))
      : wrist
          ? _arm(shoulder.dx - 38, shoulder.dy - 12, 176, 57)
          : assisted
              ? _arm(134, raised ? 83 : 103, 151, 77)
              : _Limb(_P(raised ? 133 : (half ? 136 : 153), 73), lowHand);
  return _Pose(
    shoulder: shoulder,
    hip: hip,
    arm: mainArm,
    farArm: freeArm,
    leg: jackknife
        ? _leg(204, raised ? 140 : 164, 246, 174, toe: const _P(8, -3))
        : _leg(hip.dx + 10, hip.dy + 24, hip.dx + 10, hip.dy + 44,
            toe: const _P(6, 3)),
    farLeg: jackknife
        ? _leg(190, raised ? 134 : 155, 234, 171, toe: const _P(8, -3))
        : _leg(hip.dx - 11, hip.dy + 25, hip.dx - 10, hip.dy + 44,
            toe: const _P(-6, 3)),
    attention: _P(shoulder.dx - 23, shoulder.dy),
    props: [
      _bar,
      if (jackknife) _box(226, 181, 275),
      if (assisted)
        const _Prop(_Equipment.towel, Rect.fromLTRB(143, 39, 157, 86)),
    ],
    supports: [
      highHand,
      if (!singleSide) lowHand,
      if (jackknife) const _P(242, 178),
      if (assisted) const _P(150, 77),
    ],
    front: true,
  );
}

List<_Pose> _legArt(int step) {
  if (step == 1) {
    return [
      for (final up in [false, true])
        _Pose(
          shoulder: const _P(127, 114),
          hip: const _P(160, 162),
          arm: _arm(110, 137, 110, 165, tip: const _P(-8, 2)),
          leg: _leg(
              up ? 196 : 213, up ? 113 : 170, up ? 188 : 264, up ? 164 : 175,
              toe: const _P(8, 6)),
          attention: up ? const _P(197, 113) : const _P(215, 170),
          props: [_box(89, 169, 178)],
          supports: const [_P(110, 167)],
        ),
    ];
  }
  final frog = step == 4 || step == 8;
  return [
    for (var index = 0; index < (frog ? 3 : 2); index++)
      step <= 5 ? _floorLegRaise(step, index) : _hangingLegRaise(step, index),
  ];
}

_Pose _floorLegRaise(int step, int phase) {
  final leg = switch ((step, phase)) {
    (2, 0) => _leg(199, 164, 247, 206),
    (2, 1) || (4, 1) => _leg(174, 147, 225, 154),
    (3, 0) => _leg(218, 184, 268, 201),
    (3, 1) => _leg(182, 152, 204, 103, toe: const _P(10, -5)),
    (4, 2) || (5, 1) => _leg(169, 153, 170, 103, toe: const _P(12, -4)),
    _ => _leg(218, 207, 269, 208),
  };
  return _Pose(
    shoulder: const _P(113, 204),
    hip: const _P(166, 206),
    head: const _P(89, 202),
    arm: _arm(139, 212, 167, 213, tip: const _P(8, 0)),
    leg: leg,
    attention: step == 4 && phase > 0 ? leg.contact : leg.joint,
    props: const [_mat],
    supports: const [_P(129, 215)],
  );
}

_Pose _hangingLegRaise(int step, int phase) {
  final leg = switch ((step, phase)) {
    (6, 1) || (8, 1) => _leg(214, 149, 205, 195),
    (7, 0) => _leg(166, 176, 161, 203),
    (7, 1) => _leg(206, 135, 254, 149),
    (8, 2) || (9, 1) || (10, 1) => _leg(203, 146, 251, 146),
    (9, 0) => _leg(190, 172, 220, 201),
    _ => _leg(158, 175, 157, 202),
  };
  return _Pose(
    shoulder: const _P(147, 101),
    hip: const _P(157, 144),
    arm: _arm(154, 71, 155, 43, tip: const _P(6, 0)),
    farArm: _arm(139, 70, 139, 43),
    leg: leg,
    attention: step == 8 && phase > 0 ? leg.contact : leg.joint,
    props: const [_bar],
    supports: const [_P(152, 43)],
  );
}

List<_Pose> _bridgeArt(int step) {
  if (step <= 6) {
    return [
      for (final high in [false, true]) _floorBridge(step, high)
    ];
  }
  final wall = step <= 8;
  return [
    _bridgeStanding(wall, bent: false),
    _bridgeStanding(wall, bent: true),
    _floorBridge(6, true, wall: wall),
    if (step == 7 || step == 9) _floorBridge(6, false, wall: wall),
  ];
}

_Pose _floorBridge(int step, bool high, {bool wall = false}) {
  if (step == 1) {
    return _Pose(
      shoulder: const _P(130, 204),
      hip: _P(188, high ? 171 : 206),
      head: const _P(109, 204),
      arm: _arm(155, 214, 185, 213, tip: const _P(8, 0)),
      leg: _leg(231, high ? 150 : 161, 248, 211),
      attention: _P(189, high ? 171 : 206),
      props: const [_mat],
      supports: const [_P(133, 216), _P(256, 217)],
    );
  }
  if (step == 2) {
    return _Pose(
      shoulder: _P(high ? 133 : 148, high ? 158 : 146),
      hip: _P(high ? 181 : 173, high ? 176 : 207),
      arm: _arm(128, 185, 118, 213, tip: const _P(8, 0)),
      leg: _leg(227, high ? 194 : 208, 277, 211, toe: const _P(9, -7)),
      attention: _P(180, high ? 176 : 207),
      supports: const [_P(119, 217), _P(278, 217)],
    );
  }
  final bench = step == 3;
  final onHead = step == 4;
  final ball = step == 5;
  final handX = bench ? 99.0 : 95.0;
  final handY = bench ? 166.0 : 213.0;
  final lowChest = bench ? 173.0 : (onHead || ball ? 181.0 : 204.0);
  final hipY = high ? (bench ? 140.0 : 145.0) : (ball ? 173.0 : 202.0);
  final shoulder = high
      ? _P(bench ? 133 : 121, bench ? 121 : 152)
      : _P(onHead || ball ? 126 : 135, lowChest);
  final hip = _P(185, hipY);
  return _Pose(
    shoulder: shoulder,
    hip: hip,
    arch: high ? 19 : 0,
    head: !high && onHead
        ? const _P(106, 205)
        : (!high && !ball ? _P(110, bench ? 168 : 204) : null),
    arm: _arm(high ? 112 : 92, high ? handY - 25 : handY - 28, handX, handY,
        tip: const _P(9, 2)),
    farArm: _arm(
        high ? 100 : 82, high ? handY - 28 : handY - 31, handX - 10, handY - 4,
        tip: const _P(8, 2)),
    leg: _leg(wall ? 219 : 232, high ? 154 : 159, wall ? 225 : 248, 211),
    attention: hip,
    supports: [
      _P(handX, handY + 4),
      _P(wall ? 231 : 255, 217),
      if (!high && onHead) const _P(106, 215),
    ],
    props: [
      _mat,
      if (wall) _leftWall,
      if (bench) _box(71, 170, 149),
      if (ball) _ball(182, 200, 20),
    ],
  );
}

_Pose _bridgeStanding(bool wall, {required bool bent}) => _Pose(
      shoulder: bent ? const _P(144, 130) : const _P(203, 76),
      hip: bent ? const _P(193, 140) : const _P(207, 133),
      head: bent ? const _P(124, 134) : const _P(202, 55),
      arm: bent
          ? _arm(113, 117, wall ? 83 : 94, wall ? 127 : 145,
              tip: wall ? const _P(0, -8) : const _P(-5, 7))
          : _arm(204, 48, 205, 20, tip: const _P(3, -7)),
      leg: _leg(bent ? 226 : 218, bent ? 170 : 173, 225, 211),
      props: [if (wall) _leftWall, _mat],
      supports: [
        const _P(231, 217),
        if (wall && bent) const _P(84, 126),
      ],
    );

List<_Pose> _handstandArt(int step) {
  if (step == 1) {
    return [for (var index = 0; index < 3; index++) _headstand(index)];
  }
  if (step == 2) return [for (var index = 0; index < 3; index++) _crow(index)];
  if (step == 3) {
    return [_wallEntry(false), _wallPress(3, false), _wallEntry(true)];
  }
  return [
    for (final low in [false, true]) _wallPress(step, low)
  ];
}

_Pose _headstand(int phase) {
  final holding = phase == 1;
  final exit = phase == 2;
  return _Pose(
    shoulder: const _P(187, 181),
    hip: holding ? const _P(208, 124) : _P(exit ? 211 : 223, exit ? 147 : 137),
    head: const _P(181, 205),
    arm: _arm(166, 182, 158, 211, tip: const _P(9, 3)),
    farArm: _arm(200, 187, 209, 212, tip: const _P(9, 2)),
    leg: holding
        ? _leg(230, 82, 246, 41, toe: const _P(-10, -5))
        : _leg(exit ? 239 : 237, exit ? 175 : 160, exit ? 221 : 246,
            exit ? 207 : 195,
            toe: const _P(-10, 7)),
    farLeg: holding
        ? _leg(224, 76, 245, 34, toe: const _P(-10, -4))
        : _leg(237, exit ? 179 : 173, 235, 211, toe: const _P(-6, 4)),
    attention: _P(220, holding ? 65 : 176),
    props: const [_mat, _rightWall],
    supports: [
      const _P(160, 217),
      const _P(182, 218),
      if (holding) const _P(252, 42),
    ],
    facing: -1,
  );
}

_Pose _crow(int phase) {
  final holding = phase == 1;
  final exit = phase == 2;
  return _Pose(
    shoulder: holding ? const _P(142, 152) : _P(153, exit ? 151 : 145),
    hip: holding ? const _P(195, 139) : _P(exit ? 205 : 201, exit ? 167 : 151),
    head: holding ? const _P(118, 146) : const _P(135, 132),
    arm: _arm(157, 180, 136, 213, tip: const _P(-10, 2)),
    farArm: _arm(151, 173, 124, 210, tip: const _P(-10, 2)),
    leg: holding
        ? _leg(160, 174, 209, 181, toe: const _P(8, 9))
        : _leg(exit ? 171 : 174, 174, exit ? 217 : 213, 211),
    farLeg: holding
        ? _leg(155, 169, 200, 174, toe: const _P(7, 8))
        : _leg(167, 170, 203, 206),
    attention: _P(211, holding ? 179 : 211),
    props: const [_mat],
    supports: const [_P(130, 217), _P(157, 177)],
    facing: -1,
  );
}

_Pose _wallEntry(bool exit) => _Pose(
      shoulder: const _P(169, 154),
      hip: _P(exit ? 208 : 200, exit ? 139 : 126),
      arm: _arm(171, 185, 172, 213, tip: const _P(-8, 2)),
      farArm: _arm(157, 180, 156, 211, tip: const _P(-7, 3)),
      leg: exit
          ? _leg(233, 168, 212, 210, toe: const _P(8, 5))
          : _leg(232, 76, 246, 36, toe: const _P(-8, -7)),
      farLeg: exit
          ? _leg(234, 115, 245, 79, toe: const _P(-6, -7))
          : _leg(228, 157, 222, 205, toe: const _P(-8, 7)),
      attention: _P(241, exit ? 172 : 70),
      props: const [_rightWall, _mat],
      supports: const [_P(169, 218)],
      facing: -1,
    );

_Pose _wallPress(int step, bool low) {
  final narrow = step == 6;
  final ball = step == 7;
  final oneHand = step == 8 || step == 10;
  final lever = step == 9;
  final half = step == 4 || step == 8;
  final shoulderY = low ? (half ? 164.0 : 180.0) : 143.0;
  final useShift = oneHand || lever;
  final handX = useShift ? 214.0 : (narrow ? 207.0 : 212.0);
  return _Pose(
    shoulder: _P(useShift ? 212 : 207, shoulderY),
    hip: _P(227, shoulderY - 50),
    arm: _arm(low ? (useShift ? 233 : 227) : handX,
        low ? (half ? 183 : 188) : 180, handX, 214,
        tip: const _P(-7, 1)),
    farArm: oneHand
        ? _arm(176, shoulderY - 1, 145, shoulderY - 13)
        : lever
            ? _arm(172, shoulderY + 20, 144, 214, tip: const _P(-9, 0))
            : ball
                ? _arm(177, shoulderY + 16, 162, 177, tip: const _P(-5, 3))
                : _arm(low ? (narrow ? 183 : 171) : (narrow ? 196 : 186),
                    low ? (half ? 181 : 187) : 175, narrow ? 195 : 183, 210,
                    tip: const _P(-6, 3)),
    leg: _leg(237, shoulderY - 85, 247, shoulderY - 114, toe: const _P(-8, -6)),
    farLeg:
        _leg(233, shoulderY - 91, 247, shoulderY - 122, toe: const _P(-8, -6)),
    attention: _P(202, shoulderY),
    props: [
      _rightWall,
      _mat,
      if (ball) _ball(162, 200, 20),
    ],
    supports: [
      _P(handX - 3, 218),
      _P(251, shoulderY - 116),
      if (ball) const _P(162, 181),
      if (lever) const _P(140, 218),
    ],
    facing: -1,
  );
}
