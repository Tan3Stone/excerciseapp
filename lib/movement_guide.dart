import 'catalog.dart';

enum GuideCoach {
  warm('温和女声'),
  calm('沉稳男声');

  const GuideCoach(this.label);
  final String label;

  String clip(GuideVoice voice) => '${name}_${voice.name.toLowerCase()}';
}

enum GuideBreath {
  inhale('吸气'),
  exhale('呼气'),
  natural('自然呼吸');

  const GuideBreath(this.label);
  final String label;
}

enum GuideVoice {
  ready('准备好，跟我一起慢慢来。'),
  lower('吸气，下放。'),
  steady('稳住。'),
  press('呼气，推起。'),
  squat('吸气，下蹲。'),
  stand('呼气，站起来。'),
  tuck('呼气，收膝。'),
  foldLegs('吸气，收膝。'),
  extendLegs('吸气，伸腿。'),
  driveLegs('呼气，伸腿。'),
  pull('呼气，向上拉。'),
  lift('呼气，抬腿。'),
  straighten('伸直。'),
  raiseHips('把髋抬起来。'),
  breatheRaiseHips('呼气，抬髋。'),
  lowerHips('慢慢放下来。'),
  reachWall('双手扶好墙。'),
  walkDown('双手沿墙慢慢往下移。'),
  walkUp('双手沿着墙，慢慢往上移。'),
  reachFloor('双手撑地，慢慢成桥。'),
  returnStanding('回到站姿，站稳。'),
  backBend('慢慢向后弯。'),
  enter('慢慢就位，准备好了再开始。'),
  hold('保持自然呼吸。'),
  exit('好，慢慢退出来。'),
  switchSide('换到右边，准备好了再开始。'),
  confirm('这一组结束了。'),
  rest('放松一下，休息一会儿。'),
  shortRest('休息。'),
  nextSet('好，我们准备下一组。'),
  done('今天的跟练结束了，辛苦啦。'),
  lowerSlow('吸气，慢慢放。'),
  pushUp('呼气，推起来。'),
  pauseBriefly('停一下。'),
  squatSlow('吸气，往下蹲。'),
  standTall('呼气，起身。'),
  pullUp('呼气，拉起来。'),
  liftLegs('呼气，腿抬高。'),
  drawIn('呼气，收回膝盖。'),
  liftHips('髋部抬高。'),
  lowerGently('控制住，放低。');

  const GuideVoice(this.words);
  final String words;

  GuideVoice forRep(int index) {
    if (index.isEven) return this;
    return switch (this) {
      lower => lowerSlow,
      steady => pauseBriefly,
      press => pushUp,
      squat => squatSlow,
      stand => standTall,
      pull => pullUp,
      lift => liftLegs,
      tuck => drawIn,
      raiseHips => liftHips,
      lowerHips => lowerGently,
      _ => this,
    };
  }
}

class GuidePhase {
  const GuidePhase(
    this.title,
    this.seconds,
    this.pose,
    this.breath,
    this.voice,
    this.cue,
  );

  final String title;
  final int seconds;
  final int pose;
  final GuideBreath breath;
  final GuideVoice voice;
  final String cue;
}

class MovementGuide {
  const MovementGuide(this.poses, this.phases);

  final List<String> poses;
  final List<GuidePhase> phases;

  int get cycleSeconds =>
      phases.fold(0, (total, phase) => total + phase.seconds);
}

MovementGuide? guideFor(Exercise exercise) {
  final step = exercise.step;
  if (step == null) return null;
  return _guides[exercise.family]![step - 1];
}

const _in = GuideBreath.inhale;
const _out = GuideBreath.exhale;
const _easy = GuideBreath.natural;

MovementGuide _press(String start, String end, String lower, String back) =>
    MovementGuide([
      start,
      end
    ], [
      GuidePhase('下放', 2, 1, _in, GuideVoice.lower, lower),
      const GuidePhase('停顿', 1, 1, _easy, GuideVoice.steady, '稳住姿势，保持自然呼吸。'),
      GuidePhase('推起', 2, 0, _out, GuideVoice.press, back),
    ]);

MovementGuide _squat(String start, String end, String lower, String back) =>
    MovementGuide([
      start,
      end
    ], [
      GuidePhase('下蹲', 2, 1, _in, GuideVoice.squat, lower),
      const GuidePhase('停顿', 1, 1, _easy, GuideVoice.steady, '稳住重心。'),
      GuidePhase('站起', 2, 0, _out, GuideVoice.stand, back),
    ]);

MovementGuide _pull(String start, String end, String up, String down) =>
    MovementGuide([
      start,
      end
    ], [
      GuidePhase('上拉', 2, 1, _out, GuideVoice.pull, up),
      const GuidePhase('停顿', 1, 1, _easy, GuideVoice.steady, '保持肩部稳定。'),
      GuidePhase('回落', 2, 0, _in, GuideVoice.lower, down),
    ]);

MovementGuide _leg(String start, String end, String up, String down,
        {bool tuck = false, bool seated = false}) =>
    MovementGuide([
      start,
      end
    ], [
      GuidePhase(
        tuck ? '收膝' : '举腿',
        2,
        1,
        _out,
        tuck ? GuideVoice.tuck : GuideVoice.lift,
        up,
      ),
      const GuidePhase('停顿', 1, 1, _easy, GuideVoice.steady, '稳住骨盆。'),
      GuidePhase('还原', 2, 0, _in,
          seated ? GuideVoice.extendLegs : GuideVoice.lower, down),
    ]);

MovementGuide _frog(String start, String end, String up, String down) =>
    MovementGuide([
      start,
      '屈腿抬高',
      end
    ], [
      GuidePhase('屈腿上举', 2, 1, _out, GuideVoice.lift, up),
      const GuidePhase(
          '高位伸膝', 1, 2, _easy, GuideVoice.straighten, '保持大腿高度，伸直双膝。'),
      GuidePhase('直腿下放', 2, 0, _in, GuideVoice.lower, down),
    ]);

MovementGuide _bridge(String start, String end, String up, String down,
        {bool breatheWithMovement = false}) =>
    MovementGuide([
      start,
      end
    ], [
      GuidePhase(
          '抬起',
          2,
          1,
          breatheWithMovement ? _out : _easy,
          breatheWithMovement
              ? GuideVoice.breatheRaiseHips
              : GuideVoice.raiseHips,
          up),
      const GuidePhase('停顿', 1, 1, _easy, GuideVoice.steady, '稳住支点，自然呼吸。'),
      GuidePhase('放低', 2, 0, breatheWithMovement ? _in : _easy,
          breatheWithMovement ? GuideVoice.lower : GuideVoice.lowerHips, down),
    ]);

MovementGuide _hold(
        List<String> poses, String enter, String hold, String exit) =>
    MovementGuide(poses, [
      GuidePhase('就位', 0, 0, _easy, GuideVoice.enter, enter),
      GuidePhase('保持', 0, 1, _easy, GuideVoice.hold, hold),
      GuidePhase('退出', 0, 2, _easy, GuideVoice.exit, exit),
    ]);

final _guides = <ExerciseFamily, List<MovementGuide>>{
  ExerciseFamily.push: [
    _press('手臂伸直撑墙', '身体靠近墙面', '双脚站稳，弯肘让胸靠近墙。', '用手推墙，让身体一起远离墙。'),
    _press('高台斜撑', '胸靠近台沿', '肩到脚保持一线，慢慢屈肘。', '双掌推稳台面，回到斜撑。'),
    _press('跪姿伸臂', '跪姿底位', '肩、髋、膝保持一线，胸部向下。', '双手推地，髋部随胸一起抬起。'),
    _press('高位支撑', '降到半程', '胸部向下到半程标记，肩髋一起移动。', '从半程标记推回伸臂位置。'),
    _press('高位支撑', '底部姿势', '肩、髋、脚跟保持一线，胸部靠近地面。', '双手推地，让肩髋一起回到高位。'),
    _press('双手靠拢', '肘靠近体侧', '肘贴近身体，胸部向靠拢的双手下降。', '保持窄手位，推回伸臂。'),
    _press('一手撑球', '偏重底位', '稳住球，胸部偏向撑地一侧下放。', '撑地手主推，另一手稳住球。'),
    _press('单手高位', '单臂半程', '空闲手收在背后，胸部下降到半程。', '用支撑手推地，保持肩髋朝向地面。'),
    _press('辅助臂伸向侧方', '主力侧底位', '支撑臂屈肘，辅助臂顺势将球送向外侧。', '由撑地侧推起，辅助臂保持伸展。'),
    _press('单臂高位', '单臂底位', '双脚分开稳住身体，支撑臂控制下降。', '单掌推回高位，肩髋一起抬起。'),
  ],
  ExerciseFamily.squat: [
    const MovementGuide([
      '肩背支撑、双腿伸展',
      '屈髋收膝'
    ], [
      GuidePhase('屈髋收膝', 2, 1, _in, GuideVoice.foldLegs, '双手托稳躯干，弯曲髋膝。'),
      GuidePhase('停顿', 1, 1, _easy, GuideVoice.steady, '肩背留在垫上，保持自然呼吸。'),
      GuidePhase('伸腿', 2, 0, _out, GuideVoice.driveLegs, '双腿沿上方伸展，保持躯干稳定。'),
    ]),
    _squat('俯身扶低台', '扶台下蹲', '双手留在低台，屈膝让髋部降下。', '双脚向下发力，手臂适量辅助。'),
    _squat('直立扶支点', '扶手底位', '扶稳支点，脚掌着地并降低髋部。', '双腿伸展，双手继续辅助平衡。'),
    _squat('站立准备', '大腿接近水平', '向后坐髋，下蹲至大腿接近水平。', '双脚踩稳，伸髋伸膝站直。'),
    _squat('站立准备', '完整蹲幅', '屈髋屈膝，下降到能保持脚跟着地的深度。', '双脚蹬地，髋和胸一起抬起。'),
    _squat('双脚并拢', '并脚底位', '两脚靠拢，膝盖沿脚尖方向弯曲。', '脚跟留在地面，双腿发力站起。'),
    _squat('一脚跟搭球', '支撑腿下蹲', '踩地腿屈膝，另一脚跟轻搭在球上。', '用踩地腿发力，稳住球再站直。'),
    _squat('单脚站稳', '单腿半程', '空闲腿伸向前，支撑腿下降到半程。', '脚掌踩稳并站起，保持单脚平衡。'),
    _squat('单脚与低支点', '底位扶支点', '支撑腿控制下降，手靠近低支点。', '手可辅助起身初段，随后由支撑腿站起。'),
    _squat('单腿站立', '完整单腿深蹲', '让前伸的腿保持离地，支撑腿控制下降。', '支撑脚稳踩地面，控制站回起点。'),
  ],
  ExerciseFamily.pull: [
    _pull('抓杆后倾', '胸部靠近支点', '固定双脚，拉近胸部并保持身体挺直。', '逐渐伸直手臂，回到可控制的后倾位置。'),
    _pull('低杠下斜身', '胸部靠近低杠', '脚跟着地，把胸部拉向横杠。', '慢慢伸臂，肩到脚仍成一线。'),
    _pull('脚跟搭台', '腿辅助拉起', '靠低台上的双脚分担重量，把身体拉高。', '双脚继续搭稳，控制回落。'),
    _pull('肘约直角', '下巴过杠', '从半程位置继续拉高。', '回到肘弯约直角的位置。'),
    _pull('双手悬垂', '下巴过杠', '肩部稳住，再把下巴拉过杠。', '从高位控制下放，回到伸臂。'),
    _pull('双手靠拢悬垂', '窄握高位', '双手靠拢，肘向下带动身体上升。', '保持窄握，控制伸臂。'),
    _pull('辅助手握腕', '偏重高位', '主力手握杠，辅助手握住同侧手腕。', '用主力侧承重，双手配合控制回落。'),
    _pull('单臂半程', '单臂拉高', '从肘部弯曲的起点拉到下巴过杠。', '控制地回到单臂半程。'),
    _pull('一手抓杠一手抓巾', '毛巾辅助高位', '握杠侧主拉，另一手在较低处握毛巾。', '保持辅助手位置，控制下放。'),
    _pull('单手悬垂', '单臂过杠', '稳住悬垂肩，把身体拉到下巴过杠。', '用同一侧控制回到悬垂。'),
  ],
  ExerciseFamily.leg: [
    _leg('凳边伸腿', '双膝靠近躯干', '双手扶牢凳面，膝盖向身体收起。', '双腿慢慢伸出，保持上身稳定。',
        tuck: true, seated: true),
    _leg('仰卧屈膝', '屈膝抬高', '膝角保持，双膝向躯干抬起。', '保持膝角，将脚控制放低。', tuck: true),
    _leg('平卧、膝盖微屈', '微屈双腿举高', '保持膝盖微屈，从髋部把双腿举高。', '维持膝角，控制双腿落回。'),
    _frog('仰卧起点', '高位直腿', '先屈膝，再把腿抬高。', '双腿保持伸直，缓慢下放。'),
    _leg('仰卧直腿', '直腿接近垂直', '双腿并拢伸直，从髋部举起。', '双腿平稳下降，躯干留在垫上。'),
    _leg('双手悬垂', '悬垂屈膝', '稳住横杠下的身体，屈膝抬大腿。', '匀速放低，减少身体摆动。', tuck: true),
    _leg('悬垂准备', '保持微屈举高', '双腿微屈，向前举到接近水平。', '保持膝角，控制腿部回落。'),
    _frog('悬垂起点', '直腿保持水平', '稳住悬垂姿势，屈膝举腿。', '直腿慢慢下放，避免摆动。'),
    _leg('直腿约 45°', '直腿水平', '从斜向前下方的半程位置举至水平。', '回到约 45° 的起点，双腿保持直。'),
    _leg('自然悬垂', '双腿伸直举平', '以髋部带动双腿并拢前举。', '控制双腿回到自然垂直。'),
  ],
  ExerciseFamily.bridge: [
    _bridge('仰卧屈膝', '抬髋成短桥', '双脚踩地，臀部把髋向上带起。', '双肩留在垫上，慢慢放回髋部。',
        breatheWithMovement: true),
    _bridge('直腿坐地', '肩到脚跟成一线', '双掌和脚跟下压，抬髋成直线。', '控制髋部坐回，双手仍在地面。',
        breatheWithMovement: true),
    _bridge('双手借长凳支撑', '推起成高低桥', '掌根稳撑凳面，双脚蹬地，胸髋抬起。', '控制下降到起始支点。'),
    _bridge('头顶轻触垫面', '双手双脚承重', '双掌推地抬身，把重量移到手脚。', '用手脚控制下降，头顶只轻触。'),
    _bridge('腰部轻触球', '伸展成桥', '掌脚发力，把髋部抬离球。', '用手脚控制腰部回到球面。'),
    _bridge('仰卧双手在头旁', '完整桥位', '双掌双脚撑地，胸髋一同抬起。', '屈肘屈膝并控制回到垫面。'),
    const MovementGuide([
      '背向墙站立',
      '双手扶墙',
      '墙根成桥',
      '屈肘降回垫面'
    ], [
      GuidePhase('向后扶墙', 3, 1, _easy, GuideVoice.reachWall, '背向墙站稳，双手向后扶墙。'),
      GuidePhase('沿墙下行', 6, 2, _easy, GuideVoice.walkDown, '双手交替下移，控制进入桥位。'),
      GuidePhase('下放', 3, 3, _easy, GuideVoice.lowerHips, '屈肘屈膝回到垫面。'),
      GuidePhase(
          '重新站稳', 5, 0, _easy, GuideVoice.returnStanding, '准备好下一次再站回起点。'),
    ]),
    const MovementGuide([
      '背向墙站立',
      '双手扶墙',
      '墙根成桥'
    ], [
      GuidePhase('向后扶墙', 3, 1, _easy, GuideVoice.reachWall, '双脚站稳，向后找到墙面。'),
      GuidePhase('沿墙下行', 6, 2, _easy, GuideVoice.walkDown, '双手交替下移，掌脚稳住桥位。'),
      GuidePhase('沿墙上行', 6, 1, _easy, GuideVoice.walkUp, '双手沿墙向上移，重心逐渐回到脚上。'),
      GuidePhase('站起', 3, 0, _easy, GuideVoice.returnStanding, '身体伸展后再离开墙面。'),
    ]),
    const MovementGuide([
      '站立准备',
      '后弯过渡',
      '双手撑地成桥',
      '屈肘降回垫面'
    ], [
      GuidePhase('受控后弯', 3, 1, _easy, GuideVoice.backBend, '双脚站稳，伸臂后弯。'),
      GuidePhase('双掌落地', 3, 2, _easy, GuideVoice.reachFloor, '有控制地让双掌接触地面。'),
      GuidePhase('下放', 3, 3, _easy, GuideVoice.lowerHips, '有控制地回到垫面。'),
      GuidePhase(
          '重新站稳', 5, 0, _easy, GuideVoice.returnStanding, '站回起始位置，才开始下一次。'),
    ]),
    const MovementGuide([
      '站立准备',
      '后弯过渡',
      '完整桥位'
    ], [
      GuidePhase('受控后弯', 3, 1, _easy, GuideVoice.backBend, '双脚站稳，伸臂后弯。'),
      GuidePhase('掌脚成桥', 3, 2, _easy, GuideVoice.reachFloor, '让双掌有控制地接触地面。'),
      GuidePhase('带回重心', 3, 1, _easy, GuideVoice.raiseHips, '把重心带回脚上，收回双手。'),
      GuidePhase('站稳', 3, 0, _easy, GuideVoice.returnStanding, '平稳站直，再开始下一次。'),
    ]),
  ],
  ExerciseFamily.handstand: [
    _hold(['掌、头和脚建立支撑', '靠墙顶立', '屈髋落脚'], '头顶与双手找好支点，控制双脚靠墙。', '保持三点支撑，自然呼吸。',
        '屈髋缓慢放下双脚，再放松支撑。'),
    _hold(['掌撑地、脚尖触地', '膝靠上臂、双脚离地', '放双脚回地面'], '把膝部靠上臂，重心向手掌移动。',
        '双脚离地后保持平衡，自然呼吸。', '慢慢把重心后移，让双脚回到地面。'),
    _hold(['双手撑地、逐脚靠墙', '伸臂靠墙倒立', '逐脚落地'], '掌根踩实，脚跟靠墙后稳定肩部。',
        '手臂伸展，脚跟轻靠墙，自然呼吸。', '有控制地依次放下双脚。'),
    _press('双手靠墙倒立', '半程倒立撑', '靠墙屈肘，下降到半程。', '稳住肩部并推回伸臂。'),
    _press('靠墙伸臂', '头部接近垫面', '脚跟轻靠墙，控制头部下降。', '双掌推地，恢复伸臂。'),
    _press('双手窄距靠墙倒立', '窄距底位', '保持窄手位，慢慢屈肘。', '掌根推地，从窄手位推回。'),
    _press('一手撑地、一手撑球', '偏重倒立撑底位', '先稳住球面和肩部，再下降。', '双侧分担支撑，控制推回。'),
    _press('单掌靠墙支撑', '单臂下降半程', '重心留在支撑手上，下降半程。', '由支撑侧推起，保持平衡。'),
    _press('辅助臂伸展、手背触地', '主力侧屈肘', '辅助手背接触地面，控制主力臂屈肘。', '由主力侧推起，辅助臂保持伸展。'),
    _press('单臂靠墙高位', '单臂靠墙底位', '控制完整下放，保持肩部稳定。', '支撑侧控制推回伸臂。'),
  ],
};
