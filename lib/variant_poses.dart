part of 'guide_art.dart';

typedef _VariantFrame = (String, _Pose);

List<_VariantFrame> _pair(
  String start,
  String end,
  _Pose Function(bool second) draw,
) =>
    [(start, draw(false)), (end, draw(true))];

final _variantArt = <String, List<_VariantFrame>>{
  'dip': _pair('双杠支撑', '屈肘下降', _dipPose),
  'decline-push': _pair('双脚架高', '屈肘下放', _declinePush),
  'wide-push': _pair('双手宽于肩', '胸口向下', (low) => _wideSupportPush(low)),
  'superman-push': _pair('双手前伸', '长支撑下放', _longSupportPush),
  'lizard-push': _pair('双脚叠放', '三点支撑下放', _stackedFootPush),
  'plyo-push': [
    ('底部蓄力', _groundPush(5, true)),
    ('推起，双手离地', _airbornePush),
    ('屈肘缓冲', _pushLanding),
  ],
  'stretch-push': _pair('双手架高', '胸口沉到支点下方', _raisedHandPush),
  'jackknife-push': [
    ('抬髋，双臂伸展', _pike),
    ('沿弧线前移', _sweep),
  ],
  'dive-bomber': [
    ('折髋准备', _pike),
    ('胸口贴近地面前移', _sweep),
    ('向前撑起，原路回退', _sweepFinish),
  ],
  'military-push': [
    ('折髋支撑', _pike),
    ('保持髋高，屈肘向下', _pikeLow),
  ],
  'elbow-lever': [('肘托躯干，双脚悬空', _elbowLever)],
  'incline-tiger-bend': _pair('伸肘撑台', '屈肘前移', _inclineTigerBend),
  'maltese-push': _pair(
      '宽距撑在髋线附近', '保持手位，受控下放', (low) => _wideSupportPush(low, hips: true)),
  'lunge': _pair('前后站稳', '屈膝下降', (low) => _splitStance(low)),
  'elevated-lunge':
      _pair('前脚踩稳台阶', '重心移向前腿', (low) => _splitStance(low, elevated: true)),
  'sissy-squat': _pair('扶住支点', '踮脚屈膝，躯干后倾', _sissySquat),
  'hindu-squat': _pair('站直，双臂前伸', '屈膝提踵，手臂后摆', _hinduSquat),
  'plyo-jump': [
    ('屈髋屈膝蓄力', _jumpCrouch),
    ('蹬地起跳', _jumpFlight),
    ('屈膝落地', _jumpCrouch),
  ],
  'uphill-sprint': [('踩稳上一级台阶', _stairsRun)],
  'car-push': [('双手抵住车尾，后腿蹬地', _carPush)],
  'fireman-sprint': [('伙伴横跨双肩', _carryRun)],
  'sentinel-pull': [
    ('伸臂悬垂', _muscleUpHang),
    ('胸口上拉过杠', _muscleUpTransition),
    ('伸肘撑在杠上', _muscleUpSupport),
  ],
  'supine-elbow-pull': _pair('仰卧，手肘就位', '肘和脚跟撑起身体', _elbowLift),
  'bar-pull': [
    ('绿巨人式 · 向两侧拉竖杆', _hulkPull),
    ('拉弓式 · 同一根杆一推一拉', _archerPull),
    ('十字架式 · 展臂向后拉', _crucifixPull),
  ],
  'sit-up': _pair('仰卧屈膝', '控制坐起', (up) => _floorSitUp(up)),
  'janda-sit-up':
      _pair('小腿固定', '小腿向后发力，坐起', (up) => _floorSitUp(up, anchored: true)),
  'decline-sit-up': _pair('扣住高端，头低脚高', '从斜板坐起', _declineSitUp),
  'roman-chair-sit-up': _pair('双腿固定，躯干后仰', '回到坐姿', _romanSitUp),
  'twisting-sit-up':
      _pair('仰卧屈膝', '转向对侧膝', (up) => _floorSitUp(up, turn: true)),
  'russian-twist': _pair('转向一侧', '转向另一侧', _russianTwist),
  'l-sit': [('手掌下压，双腿离地', _lSit)],
  'ball-drill': _pair('胸前持球', '伸手送球', _ballToss),
  'side-leg-raise': _pair('侧卧，双腿伸直', '上侧腿抬高', _sideLegLift),
  'twisting-leg-raise': _pair('双手悬垂', '举腿并转动骨盆', _obliqueHang),
  'bow-pose': [('握足踝，抬胸和大腿', _bowPose)],
  'camel-pose': _pair('跪姿，髋在膝上方', '伸展躯干，扶住足跟', _camelPose),
  'lizard-bridge': [
    ('掌脚撑成桥位', _bridgeArt(6)[1]),
    ('抬起一臂和对侧腿', _lizardBridge),
  ],
  'back-extension': _pair('固定腿部，屈髋下放', '上身抬至与腿接近一线', _backExtension),
  'prone-leg-raise': _pair('上身贴台，双腿悬垂', '伸髋抬起双腿', _benchLegLift),
  'prone-extension': _pair('俯卧伸展', '胸口和双腿离地', _floorExtension),
  'back-handspring': [
    ('屈髋准备', _springLoad),
    ('向后翻转，掌撑经过倒立', _springSupport),
    ('双脚着地，屈膝缓冲', _springLanding),
  ],
  'marion-push': _pair('脚撑高位', '屈肘下放', _wallDeclinePush),
  'isometric-press': [('双掌抵住固定上梁', _beamPress)],
  'windmill': _pair('双臂举起', '手臂向外绕下', _armCircle),
  'handstand-walk': _pair('双掌稳定支撑', '重心移向支撑掌，另一手迈步', _walkInverted),
  'handstand-tiger-bend': _pair('倒立伸肘支撑', '双前臂贴垫', _invertedTigerBend),
};

_Pose _dipPose(bool low) => _Pose(
      shoulder: _P(low ? 168 : 181, low ? 100 : 52),
      hip: _P(low ? 185 : 184, low ? 160 : 119),
      arm: _arm(low ? 202 : 184, low ? 112 : 89, 179, 123),
      farArm: _arm(low ? 183 : 170, low ? 105 : 82, 167, 113),
      leg: _leg(182, low ? 186 : 151, low ? 209 : 200, low ? 205 : 179),
      supports: const [_P(179, 125), _P(167, 115)],
      props: const [
        _Prop(_Equipment.parallelBars, Rect.fromLTRB(86, 125, 276, 220))
      ],
      facing: -1,
    );

_Pose _declinePush(bool low) => _Pose(
      shoulder: _P(low ? 102 : 123, low ? 175 : 133),
      hip: _P(190, low ? 170 : 149),
      arm: _arm(low ? 144 : 125, low ? 178 : 177, 124, 213,
          tip: const _P(-9, 1)),
      leg: _leg(241, low ? 163 : 153, 285, 155, toe: const _P(5, 9)),
      supports: const [_P(120, 218), _P(287, 164)],
      props: [_box(261, 167, 327)],
      facing: -1,
    );

_Pose _wideSupportPush(bool low, {bool hips = false}) {
  final nearHand = hips ? 184.0 : 135.0;
  final farHand = hips ? 176.0 : 81.0;
  return _Pose(
    shoulder: _P(low ? 111 : 117, low ? 174 : 131),
    hip: _P(188, low ? 188 : 148),
    arm: _arm(low ? nearHand + (hips ? -28 : 18) : (117 + nearHand) / 2,
        low ? 184 : 174, nearHand, 214,
        tip: const _P(-9, 1)),
    farArm: _arm(low ? farHand + (hips ? -20 : 7) : (117 + farHand) / 2,
        low ? 156 : 148, farHand, 168,
        tip: const _P(-8, 1)),
    leg: _leg(238, low ? 200 : 169, 284, 201, toe: const _P(4, 8)),
    farLeg: _leg(231, low ? 179 : 156, 278, 172, toe: const _P(5, 8)),
    supports: [_P(nearHand - 4, 217), _P(farHand - 4, 171), const _P(287, 211)],
    props: const [_Prop(_Equipment.floor, Rect.fromLTRB(42, 153, 318, 220))],
    facing: -1,
  );
}

_Pose _longSupportPush(bool low) => _Pose(
      shoulder: _P(low ? 135 : 146, low ? 180 : 147),
      hip: _P(214, low ? 192 : 170),
      arm: _arm(93, low ? 190 : 179, 56, 212, tip: const _P(-9, 2)),
      leg: _leg(258, low ? 202 : 187, 300, 208, toe: const _P(5, 8)),
      supports: const [_P(51, 217), _P(303, 218)],
      facing: -1,
    );

_Pose _stackedFootPush(bool low) => _Pose(
      shoulder: _P(low ? 104 : 117, low ? 177 : 140),
      hip: _P(191, low ? 194 : 166),
      arm: _arm(low ? 147 : 121, low ? 181 : 178, 120, 213,
          tip: const _P(-9, 1)),
      farArm: _arm(low ? 132 : 109, low ? 178 : 170, 104, 208,
          tip: const _P(-8, 1)),
      leg: _leg(241, low ? 200 : 187, 280, 209, toe: const _P(5, 8)),
      farLeg: _leg(238, low ? 188 : 176, 275, 195, toe: const _P(7, 5)),
      supports: const [_P(115, 217), _P(100, 212), _P(283, 218)],
      facing: -1,
    );

final _airbornePush = _Pose(
  shoulder: const _P(117, 111),
  hip: const _P(193, 157),
  arm: _arm(133, 151, 112, 178, tip: const _P(-8, 3)),
  farArm: _arm(118, 145, 96, 170, tip: const _P(-8, 3)),
  leg: _leg(243, 184, 286, 208, toe: const _P(4, 8)),
  supports: const [_P(288, 217)],
  facing: -1,
);

final _pushLanding = _Pose(
  shoulder: const _P(109, 161),
  hip: const _P(191, 183),
  arm: _arm(143, 181, 120, 213, tip: const _P(-9, 1)),
  farArm: _arm(128, 177, 102, 209, tip: const _P(-9, 1)),
  leg: _leg(242, 196, 286, 208, toe: const _P(4, 8)),
  supports: const [_P(115, 218), _P(288, 217)],
  facing: -1,
);

_Pose _raisedHandPush(bool low) => _Pose(
      shoulder: _P(low ? 102 : 120, low ? 184 : 125),
      hip: _P(188, low ? 188 : 156),
      arm: _arm(low ? 147 : 122, low ? 151 : 149, 126, 170,
          tip: const _P(-9, 0)),
      farArm: _arm(low ? 128 : 103, low ? 147 : 145, 102, 161,
          tip: const _P(-8, 0)),
      leg: _leg(238, low ? 200 : 180, 284, 208, toe: const _P(4, 8)),
      supports: const [_P(124, 174), _P(99, 164), _P(287, 217)],
      props: [_box(73, 166, 109), _box(110, 175, 150)],
      facing: -1,
    );

final _pike = _Pose(
  shoulder: const _P(128, 139),
  hip: const _P(197, 97),
  arm: _arm(111, 176, 93, 213, tip: const _P(-8, 1)),
  leg: _leg(233, 155, 268, 210, toe: const _P(-10, 5)),
  supports: const [_P(89, 217), _P(262, 217)],
  facing: -1,
);

final _pikeLow = _Pose(
  shoulder: const _P(113, 174),
  hip: const _P(197, 101),
  arm: _arm(125, 188, 93, 213, tip: const _P(-8, 1)),
  leg: _leg(233, 157, 268, 210, toe: const _P(-10, 5)),
  supports: _pike.supports,
  facing: -1,
);

final _sweep = _Pose(
  shoulder: const _P(78, 184),
  hip: const _P(168, 165),
  arm: _arm(112, 180, 93, 213, tip: const _P(-8, 1)),
  leg: _leg(223, 188, 268, 210, toe: const _P(-10, 5)),
  supports: _pike.supports,
  facing: -1,
);

final _sweepFinish = _Pose(
  shoulder: const _P(82, 137),
  hip: const _P(162, 202),
  arm: _arm(89, 174, 93, 213, tip: const _P(-8, 1)),
  leg: _leg(216, 203, 268, 210, toe: const _P(-10, 5)),
  supports: _pike.supports,
  arch: 14,
  facing: -1,
);

final _elbowLever = _Pose(
  shoulder: const _P(114, 160),
  hip: const _P(187, 157),
  arm: _arm(155, 179, 134, 213, tip: const _P(-8, 2)),
  leg: _leg(236, 157, 285, 156, toe: const _P(11, 3)),
  supports: const [_P(130, 217), _P(157, 175)],
  facing: -1,
);

_Pose _inclineTigerBend(bool bent) => _Pose(
      shoulder: _P(bent ? 108 : 136, bent ? 111 : 87),
      hip: _P(bent ? 164 : 188, bent ? 151 : 135),
      arm: _arm(bent ? 140 : 112, bent ? 144 : 118, 98, 147,
          tip: const _P(-9, 1)),
      leg: _leg(214, bent ? 179 : 171, 265, 211, toe: const _P(-11, 4)),
      supports: const [_P(93, 151), _P(260, 217)],
      props: [_box(57, 151, 144)],
      facing: -1,
    );

_Pose _splitStance(bool low, {bool elevated = false}) {
  final footY = elevated ? 178.0 : 211.0;
  return _Pose(
    shoulder: _P(low ? 176 : 154, low ? (elevated ? 72 : 100) : 52),
    hip: _P(low ? 169 : 151, low ? (elevated ? 132 : 162) : 120),
    arm:
        _arm(low ? 178 : 157, low ? 127 : 83, low ? 180 : 164, low ? 149 : 111),
    leg: _leg(low ? 237 : 202, low ? footY - 44 : footY - 62, 230, footY,
        toe: const _P(17, 3)),
    farLeg:
        _leg(low ? 124 : 115, low ? 196 : 159, 79, 207, toe: const _P(10, 8)),
    supports: [_P(238, footY + 7), const _P(88, 218)],
    props: [if (elevated) _box(201, 186, 278)],
  );
}

_Pose _sissySquat(bool low) => _Pose(
      shoulder: _P(low ? 99 : 161, low ? 87 : 52),
      hip: _P(low ? 139 : 165, low ? 132 : 121),
      arm: _arm(low ? 160 : 197, low ? 108 : 81, 249, 109),
      leg: _leg(low ? 191 : 169, low ? 180 : 167, 164, low ? 199 : 211,
          toe: _P(16, low ? 14 : 4)),
      props: const [_Prop(_Equipment.rail, Rect.fromLTRB(246, 89, 252, 220))],
      supports: const [_P(249, 110), _P(178, 218)],
    );

_Pose _hinduSquat(bool low) => _Pose(
      shoulder: _P(low ? 174 : 170, low ? 105 : 51),
      hip: _P(low ? 155 : 173, low ? 166 : 119),
      arm: _arm(
          low ? 148 : 210, low ? 134 : 75, low ? 124 : 244, low ? 152 : 75),
      leg: _leg(low ? 216 : 174, low ? 164 : 166, 176, low ? 201 : 211,
          toe: _P(18, low ? 12 : 4)),
      supports: const [_P(191, 217)],
    );

final _jumpCrouch = _Pose(
  shoulder: const _P(181, 118),
  hip: const _P(149, 169),
  arm: _arm(159, 143, 127, 153),
  leg: _leg(200, 174, 177, 211, toe: const _P(15, 4)),
  supports: const [_P(187, 218)],
);

final _jumpFlight = _Pose(
  shoulder: const _P(166, 63),
  hip: const _P(165, 114),
  arm: _arm(192, 42, 210, 20, tip: const _P(3, -5)),
  leg: _leg(190, 151, 158, 180, toe: const _P(9, 9)),
  farLeg: _leg(169, 153, 143, 176, toe: const _P(8, 9)),
  attention: const _P(169, 119),
);

final _stairsRun = _Pose(
  shoulder: const _P(183, 54),
  hip: const _P(157, 111),
  arm: _arm(177, 86, 206, 67),
  farArm: _arm(144, 82, 120, 103),
  leg: _leg(212, 108, 224, 146, toe: const _P(12, 4)),
  farLeg: _leg(112, 145, 95, 191, toe: const _P(9, 9)),
  supports: const [_P(231, 152)],
  props: const [_Prop(_Equipment.stairs, Rect.fromLTRB(78, 108, 348, 220))],
);

final _carPush = _Pose(
  shoulder: const _P(171, 114),
  hip: const _P(111, 145),
  arm: _arm(204, 126, 232, 153, tip: const _P(1, -8)),
  farArm: _arm(194, 117, 231, 143, tip: const _P(1, -8)),
  leg: _leg(137, 172, 122, 210, toe: const _P(15, 5)),
  farLeg: _leg(85, 175, 52, 210, toe: const _P(10, 4)),
  supports: const [_P(231, 153), _P(132, 218), _P(58, 217)],
  props: const [_Prop(_Equipment.car, Rect.fromLTRB(233, 91, 342, 218))],
);

final _carryRun = _Pose(
  shoulder: const _P(180, 86),
  hip: const _P(160, 140),
  arm: _arm(197, 104, 211, 75),
  farArm: _arm(151, 112, 134, 91),
  leg: _leg(210, 141, 222, 181, toe: const _P(15, 2)),
  farLeg: _leg(118, 166, 97, 210, toe: const _P(11, 4)),
  supports: const [_P(106, 217)],
  partner: _Pose(
    shoulder: const _P(130, 76),
    hip: const _P(184, 61),
    head: const _P(114, 91),
    arm: _arm(119, 105, 136, 125),
    leg: _leg(217, 78, 215, 112, toe: const _P(9, 4)),
    farLeg: _leg(224, 68, 227, 102, toe: const _P(9, 3)),
    facing: -1,
  ),
);

const _transitionBar = _Prop(_Equipment.bar, Rect.fromLTRB(67, 104, 290, 220));

final _muscleUpHang = _Pose(
  shoulder: const _P(171, 149),
  hip: const _P(178, 178),
  arm: _arm(172, 127, 172, 107),
  farArm: _arm(153, 125, 155, 106),
  leg: _leg(160, 200, 190, 209, toe: const _P(9, 1)),
  props: const [_transitionBar],
  supports: const [_P(173, 103), _P(153, 103)],
);

final _muscleUpTransition = _Pose(
  shoulder: const _P(183, 85),
  hip: const _P(168, 141),
  arm: _arm(152, 101, 172, 107),
  farArm: _arm(140, 106, 155, 106),
  leg: _leg(175, 169, 184, 198),
  props: _muscleUpHang.props,
  supports: _muscleUpHang.supports,
);

final _muscleUpSupport = _Pose(
  shoulder: const _P(175, 46),
  hip: const _P(176, 102),
  arm: _arm(175, 79, 172, 107),
  farArm: _arm(156, 74, 155, 106),
  leg: _leg(177, 143, 181, 185),
  props: _muscleUpHang.props,
  supports: _muscleUpHang.supports,
);

_Pose _elbowLift(bool up) => _Pose(
      shoulder: _P(113, up ? 168 : 197),
      hip: _P(187, up ? 186 : 204),
      arm: _arm(126, 214, 144, up ? 181 : 185, tip: const _P(2, -4)),
      leg: _leg(236, up ? 195 : 207, 280, 211, toe: const _P(5, -12)),
      supports: const [_P(129, 217), _P(279, 218)],
      props: const [_mat],
    );

const _leftRail = _Prop(_Equipment.rail, Rect.fromLTRB(94, 39, 102, 220));
const _rightRail = _Prop(_Equipment.rail, Rect.fromLTRB(258, 39, 266, 220));

final _hulkPull = _Pose(
  shoulder: const _P(180, 73),
  hip: const _P(180, 133),
  arm: _arm(228, 94, 202, 91),
  farArm: _arm(132, 94, 158, 91),
  leg: _leg(203, 175, 216, 211),
  farLeg: _leg(157, 175, 144, 211, toe: const _P(-12, 4)),
  props: const [
    _Prop(_Equipment.rail, Rect.fromLTRB(154, 39, 162, 220)),
    _Prop(_Equipment.rail, Rect.fromLTRB(198, 39, 206, 220)),
  ],
  supports: const [_P(158, 91), _P(202, 91)],
  front: true,
);

final _archerPull = _Pose(
  shoulder: const _P(177, 77),
  hip: const _P(165, 135),
  arm: _arm(223, 103, 260, 91),
  farArm: _arm(215, 71, 260, 57),
  leg: _leg(179, 172, 182, 211),
  farLeg: _leg(148, 172, 138, 211),
  props: const [_rightRail],
  supports: const [_P(261, 57), _P(261, 91)],
);

final _crucifixPull = _Pose(
  shoulder: const _P(180, 80),
  hip: const _P(180, 136),
  arm: _arm(232, 80, 259, 80),
  farArm: _arm(128, 80, 101, 80),
  leg: _leg(191, 173, 191, 211),
  farLeg: _leg(169, 173, 169, 211, toe: const _P(-12, 4)),
  props: const [_leftRail, _rightRail],
  supports: const [_P(99, 80), _P(261, 80)],
  front: true,
);

_Pose _floorSitUp(bool up, {bool anchored = false, bool turn = false}) => _Pose(
      shoulder: _P(up ? 158 : 88, up ? 127 : 200),
      hip: const _P(172, 204),
      arm: up && turn
          ? _arm(208, 150, 181, 136)
          : _arm(up ? 182 : 119, up ? 151 : 179, up ? 160 : 99, up ? 139 : 183),
      farArm: turn && up ? _arm(174, 150, 186, 155) : null,
      leg: _leg(222, 160, 259, 211, toe: const _P(14, 3)),
      farLeg: _leg(212, 155, 243, 208, toe: const _P(12, 4)),
      props: [
        _mat,
        if (anchored)
          const _Prop(_Equipment.towel, Rect.fromLTRB(249, 187, 268, 203)),
      ],
      supports: [
        const _P(268, 218),
        if (anchored) const _P(257, 195),
      ],
    );

_Pose _declineSitUp(bool up) => _Pose(
      shoulder: _P(up ? 174 : 102, up ? 113 : 176),
      hip: const _P(172, 157),
      arm: _arm(up ? 196 : 133, up ? 131 : 160, up ? 183 : 116, up ? 122 : 158),
      leg: _leg(224, 110, 268, 113, toe: const _P(7, -9)),
      farLeg: _leg(218, 103, 259, 106, toe: const _P(7, -9)),
      props: const [
        _Prop(_Equipment.declineBench, Rect.fromLTRB(65, 122, 285, 205)),
        _Prop(_Equipment.towel, Rect.fromLTRB(251, 107, 279, 116)),
      ],
      supports: const [_P(265, 112)],
    );

_Pose _romanSitUp(bool up) => _Pose(
      shoulder: _P(up ? 158 : 86, up ? 78 : 132),
      hip: const _P(157, 137),
      arm: _arm(up ? 177 : 110, up ? 102 : 110, up ? 165 : 96, up ? 88 : 115),
      leg: _leg(214, 134, 275, 140, toe: const _P(8, -12)),
      props: const [
        _Prop(_Equipment.bench, Rect.fromLTRB(134, 153, 187, 220)),
        _Prop(_Equipment.bench, Rect.fromLTRB(248, 155, 295, 220)),
        _Prop(_Equipment.towel, Rect.fromLTRB(261, 125, 281, 135)),
      ],
      supports: const [_P(155, 149), _P(273, 138)],
    );

_Pose _russianTwist(bool right) => _Pose(
      shoulder: _P(right ? 194 : 166, 112),
      hip: const _P(180, 163),
      arm: _arm(right ? 222 : 161, 146, right ? 243 : 116, 151),
      farArm: _arm(right ? 196 : 139, 139, right ? 231 : 111, 146),
      leg: _leg(205, 179, 217, 211),
      farLeg: _leg(155, 179, 143, 211, toe: const _P(-12, 4)),
      attention: _P(right ? 237 : 116, 149),
      props: const [_Prop(_Equipment.bench, Rect.fromLTRB(137, 173, 223, 220))],
      front: true,
    );

final _lSit = _Pose(
  shoulder: const _P(116, 133),
  hip: const _P(124, 192),
  arm: _arm(114, 176, 111, 213, tip: const _P(8, 1)),
  farArm: _arm(98, 166, 97, 209, tip: const _P(7, 1)),
  leg: _leg(184, 183, 249, 185, toe: const _P(12, 0)),
  supports: const [_P(115, 217), _P(100, 213)],
);

_Pose _ballToss(bool released) => _Pose(
      shoulder: _P(released ? 145 : 140, 57),
      hip: const _P(135, 120),
      arm: _arm(
          released ? 177 : 145, 78, released ? 209 : 163, released ? 79 : 68),
      farArm: _arm(
          released ? 176 : 140, 72, released ? 209 : 156, released ? 68 : 59),
      leg: _leg(158, 165, 160, 211),
      farLeg: _leg(107, 164, 98, 211),
      attention: _P(released ? 234 : 173, 64),
      props: [_ball(released ? 234 : 173, 64, 13), _rightWall],
    );

_Pose _sideLegLift(bool up) => _Pose(
      shoulder: const _P(111, 182),
      hip: const _P(180, 195),
      arm: _arm(106, 214, 88, 180),
      leg:
          _leg(233, up ? 165 : 200, 280, up ? 132 : 203, toe: const _P(6, -10)),
      farLeg: _leg(236, 207, 283, 211, toe: const _P(6, -9)),
      attention: _P(252, up ? 150 : 199),
      props: const [_mat],
    );

_Pose _obliqueHang(bool up) => _Pose(
      shoulder: const _P(174, 97),
      hip: _P(up ? 187 : 174, up ? 142 : 145),
      arm: _arm(205, 72, 207, 46, tip: const _P(0, -6)),
      farArm: _arm(142, 70, 142, 46, tip: const _P(0, -6)),
      leg: _leg(up ? 227 : 183, up ? 119 : 176, up ? 218 : 183, up ? 160 : 206,
          toe: const _P(9, 2)),
      farLeg: _leg(
          up ? 208 : 165, up ? 125 : 173, up ? 194 : 165, up ? 157 : 202,
          toe: const _P(8, 3)),
      attention: _P(up ? 219 : 176, up ? 123 : 180),
      props: const [_bar],
      supports: const [_P(142, 43), _P(207, 43)],
      front: true,
    );

final _bowPose = _Pose(
  shoulder: const _P(110, 163),
  hip: const _P(177, 198),
  arm: _arm(149, 153, 208, 138, tip: const _P(5, -4)),
  farArm: _arm(144, 146, 201, 131),
  leg: _leg(235, 174, 211, 136, toe: const _P(-8, -7)),
  farLeg: _leg(226, 168, 202, 128, toe: const _P(-8, -7)),
  supports: const [_P(210, 138), _P(175, 217)],
  props: const [_mat],
  arch: 12,
  facing: -1,
);

_Pose _camelPose(bool arched) => _Pose(
      shoulder: _P(arched ? 169 : 134, arched ? 117 : 75),
      hip: _P(arched ? 123 : 134, 143),
      arm: _arm(arched ? 188 : 144, arched ? 155 : 108, arched ? 211 : 139,
          arched ? 202 : 141),
      leg: _leg(130, 212, 210, 209, toe: const _P(9, 3)),
      props: const [_mat],
      supports: [const _P(131, 217), if (arched) const _P(211, 205)],
      arch: arched ? 18 : 0,
      facing: -1,
    );

final _lizardBridge = _Pose(
  shoulder: const _P(123, 146),
  hip: const _P(188, 138),
  head: const _P(105, 149),
  arm: _arm(103, 177, 92, 213, tip: const _P(-8, 1)),
  farArm: _arm(102, 111, 81, 79, tip: const _P(-4, -5)),
  leg: _leg(229, 154, 252, 211, toe: const _P(13, 4)),
  farLeg: _leg(232, 111, 272, 82, toe: const _P(10, -4)),
  supports: const [_P(87, 218), _P(260, 218)],
  arch: 10,
  facing: -1,
);

_Pose _backExtension(bool up) => _Pose(
      shoulder: _P(up ? 106 : 133, up ? 133 : 177),
      hip: const _P(180, 139),
      arm: _arm(up ? 131 : 155, up ? 155 : 185, up ? 112 : 137, up ? 140 : 178),
      leg: _leg(235, 150, 280, 161, toe: const _P(9, 4)),
      props: const [
        _Prop(_Equipment.bench, Rect.fromLTRB(160, 153, 207, 220)),
        _Prop(_Equipment.bench, Rect.fromLTRB(261, 168, 295, 220)),
        _Prop(_Equipment.towel, Rect.fromLTRB(266, 150, 287, 158)),
      ],
      supports: const [_P(180, 151), _P(279, 158)],
      facing: -1,
    );

_Pose _benchLegLift(bool up) => _Pose(
      shoulder: const _P(101, 119),
      hip: const _P(182, 124),
      arm: _arm(108, 143, 83, 132, tip: const _P(-5, -4)),
      leg: _leg(up ? 232 : 217, up ? 124 : 162, up ? 284 : 243, up ? 123 : 203,
          toe: const _P(9, 4)),
      attention: _P(up ? 246 : 228, up ? 123 : 186),
      props: const [_Prop(_Equipment.bench, Rect.fromLTRB(78, 137, 189, 220))],
      supports: const [_P(84, 135), _P(178, 135)],
      facing: -1,
    );

_Pose _floorExtension(bool up) => _Pose(
      shoulder: _P(106, up ? 171 : 202),
      hip: const _P(180, 204),
      arm: _arm(86, up ? 173 : 206, 57, up ? 166 : 211, tip: const _P(-7, 0)),
      leg: _leg(232, up ? 187 : 205, 285, up ? 174 : 211, toe: const _P(9, 2)),
      props: const [_mat],
      supports: const [_P(177, 217)],
      arch: up ? 12 : 0,
      facing: -1,
    );

final _springLoad = _Pose(
  shoulder: const _P(133, 93),
  hip: const _P(153, 155),
  arm: _arm(162, 117, 191, 128),
  leg: _leg(102, 171, 114, 210, toe: const _P(-14, 4)),
  props: const [_mat],
  supports: const [_P(107, 217)],
  facing: -1,
);

final _springSupport = _Pose(
  shoulder: const _P(220, 150),
  hip: const _P(199, 95),
  arm: _arm(227, 179, 231, 213, tip: const _P(-8, 1)),
  farArm: _arm(215, 174, 217, 210, tip: const _P(-7, 1)),
  leg: _leg(174, 64, 154, 36, toe: const _P(-8, -8)),
  arch: 8,
  props: const [_mat],
  supports: const [_P(228, 217), _P(214, 214)],
);

final _springLanding = _Pose(
  shoulder: const _P(238, 106),
  hip: const _P(272, 154),
  arm: _arm(211, 110, 182, 94, tip: const _P(-6, -2)),
  leg: _leg(225, 170, 248, 210, toe: const _P(-15, 4)),
  props: const [_mat],
  supports: const [_P(238, 217)],
  facing: -1,
);

_Pose _wallDeclinePush(bool low) => _Pose(
      shoulder: _P(low ? 121 : 139, low ? 173 : 131),
      hip: _P(low ? 171 : 189, low ? 135 : 113),
      arm: _arm(low ? 164 : 139, low ? 174 : 176, 137, 213,
          tip: const _P(-8, 1)),
      leg: _leg(221, low ? 112 : 100, 247, 79, toe: const _P(3, -10)),
      supports: const [_P(133, 217), _P(252, 77)],
      props: const [_rightWall],
      facing: -1,
    );

final _beamPress = _Pose(
  shoulder: const _P(180, 102),
  hip: const _P(180, 151),
  arm: _arm(207, 76, 207, 45, tip: const _P(7, -2)),
  farArm: _arm(153, 76, 153, 45, tip: const _P(-7, -2)),
  leg: _leg(195, 180, 205, 211),
  farLeg: _leg(165, 180, 155, 211, toe: const _P(-12, 4)),
  props: const [_Prop(_Equipment.beam, Rect.fromLTRB(116, 28, 244, 43))],
  supports: const [_P(208, 44), _P(152, 44)],
  front: true,
);

_Pose _armCircle(bool down) => _Pose(
      shoulder: const _P(180, 83),
      hip: const _P(180, 139),
      arm: _arm(
          down ? 233 : 209, down ? 107 : 57, down ? 262 : 215, down ? 133 : 26),
      farArm: _arm(
          down ? 127 : 151, down ? 107 : 57, down ? 98 : 145, down ? 133 : 26),
      leg: _leg(195, 175, 207, 211),
      farLeg: _leg(165, 175, 153, 211, toe: const _P(-12, 4)),
      attention: _P(down ? 251 : 219, down ? 127 : 31),
      front: true,
    );

_Pose _walkInverted(bool stepping) => _Pose(
      shoulder: _P(stepping ? 155 : 166, 141),
      hip: _P(stepping ? 153 : 166, 87),
      arm: _arm(
          stepping ? 188 : 181, 175, stepping ? 203 : 185, stepping ? 195 : 213,
          tip: const _P(8, 1)),
      farArm: _arm(151, 174, 150, 210, tip: const _P(-7, 2)),
      leg: _leg(stepping ? 166 : 175, 61, stepping ? 168 : 176, 33,
          toe: const _P(5, -9)),
      farLeg: _leg(stepping ? 143 : 155, 59, stepping ? 139 : 155, 29,
          toe: const _P(3, -8)),
      attention: _P(stepping ? 203 : 183, stepping ? 197 : 214),
      supports: [const _P(147, 216), if (!stepping) const _P(188, 217)],
      props: const [_mat],
    );

_Pose _invertedTigerBend(bool low) => _Pose(
      shoulder: _P(low ? 161 : 173, low ? 168 : 139),
      hip: _P(low ? 177 : 173, low ? 110 : 83),
      arm: _arm(low ? 179 : 178, low ? 212 : 177, low ? 141 : 178, 212,
          tip: const _P(-8, 1)),
      farArm: _arm(low ? 166 : 164, low ? 206 : 174, low ? 129 : 160, 207,
          tip: const _P(-8, 1)),
      leg: _leg(low ? 183 : 173, low ? 75 : 54, low ? 188 : 173, low ? 41 : 25,
          toe: const _P(6, -8)),
      supports: [if (low) const _P(166, 216) else const _P(173, 216)],
      props: const [_mat],
      facing: -1,
    );
