part of 'catalog.dart';

const _push = ExerciseFamily.push;
const _squat = ExerciseFamily.squat;
const _pull = ExerciseFamily.pull;
const _leg = ExerciseFamily.leg;
const _bridge = ExerciseFamily.bridge;
const _handstand = ExerciseFamily.handstand;

const _pushSteps = [
  Exercise.step(_push, 1, '墙壁俯卧撑', '稳固墙面', '面对墙站立，手掌撑墙。保持躯干与腿连成一线，屈肘靠近墙面，再推回。'),
  Exercise.step(
      _push, 2, '上斜俯卧撑', '稳固的高台', '双手撑在高台边缘，脚尖着地。保持躯干平直，让胸部靠近支撑面，再伸肘推起。'),
  Exercise.step(
      _push, 3, '膝盖俯卧撑', '地面或训练垫', '以双膝和双手为支点，膝到肩保持一线。屈肘下放，再把身体推回起始位置。'),
  Exercise.step(
      _push, 4, '半俯卧撑', '地面、触高标记', '用标准俯卧撑的起始姿势，控制身体降至半程标记，再推回。髋部随胸部一同移动。'),
  Exercise.step(_push, 5, '标准俯卧撑', '地面', '以手掌和脚尖支撑，收紧躯干。屈肘让胸部贴近地面，再推回伸臂位置。'),
  Exercise.step(_push, 6, '窄距俯卧撑', '地面', '双手靠拢，肘部贴近身体两侧。保持身体成一线，控制下放并推起。'),
  Exercise.step(
      _push, 7, '偏重俯卧撑', '地面、可控的球', '一手撑地，另一手置于球上。在较低一侧承担更多重量，保持双肩平稳，完成后换侧。',
      perSide: true),
  Exercise.step(
      _push, 8, '单臂半俯卧撑', '地面、触高标记', '单手支撑，空闲手收在身后。控制胸部下放至半程标记，再推回，尽量保持躯干朝向地面。',
      perSide: true),
  Exercise.step(
      _push, 9, '杠杆俯卧撑', '地面、可控的球', '主力手撑地，辅助臂伸向侧方并以手掌接触球。由主力侧完成推起，辅助侧负责平衡。',
      perSide: true),
  Exercise.step(_push, 10, '单臂俯卧撑', '地面', '单手在躯干下方支撑，空闲手收在背后。保持肩髋稳定，做完整的下放与推起。',
      perSide: true),
];

const _squatSteps = [
  Exercise.step(
      _squat, 1, '肩倒立深蹲', '训练垫', '以肩背支撑，双手托住躯干，双腿朝上。髋膝屈曲并收膝，然后重新伸直双腿。'),
  Exercise.step(
      _squat, 2, '折刀深蹲', '稳固的低台', '双脚着地，俯身把双手放在身前低台。屈膝下蹲，用手臂分担一部分重量，再站起。'),
  Exercise.step(
      _squat, 3, '支撑深蹲', '稳固的齐髋扶手', '双手扶住身前支点，控制下蹲深度，再由双腿发力站起。手臂提供辅助和平衡。'),
  Exercise.step(_squat, 4, '半深蹲', '地面', '双腿分开站立，屈髋屈膝下蹲至大腿接近水平，再站起。脚掌保持着地。'),
  Exercise.step(_squat, 5, '标准深蹲', '地面', '双脚站稳，髋部顺着膝部弯曲下沉到完整幅度，再用双脚蹬地站起。'),
  Exercise.step(_squat, 6, '窄距深蹲', '地面', '双脚并拢，在脚跟保持着地的情况下缓慢下蹲，然后站直。'),
  Exercise.step(
      _squat, 7, '偏重深蹲', '地面、可控的球', '一脚踩地承担大部分重量，另一脚前伸、脚跟搭在球上。以支撑腿屈伸完成动作。',
      perSide: true),
  Exercise.step(_squat, 8, '单腿半深蹲', '地面', '抬起一腿向前，支撑腿只下蹲到半程。站起时维持单脚平衡，完成后换腿。',
      perSide: true),
  Exercise.step(
      _squat, 9, '单腿辅助深蹲', '地面、稳妥的低支点', '单脚下蹲到完整幅度，另一腿伸向前方。起身初段可用手撑住低支点分担重量。',
      perSide: true),
  Exercise.step(
      _squat, 10, '单腿深蹲', '地面', '以一条腿完成下蹲与站起，另一条腿伸在身体前方。控制下降速度，保持支撑脚稳定。',
      perSide: true),
];

const _pullSteps = [
  Exercise.step(
      _pull, 1, '垂直引体', '稳固的竖杆或门框', '面向支撑物抓牢，身体后倾到手臂伸直。把胸部拉近握点，再控制回到起点。'),
  Exercise.step(
      _pull, 2, '水平引体向上', '稳固低横杠', '在低杠下握杠，脚跟着地，保持肩到脚连成一线。把胸部拉向横杠，再缓慢下放。'),
  Exercise.step(
      _pull, 3, '折刀引体向上', '横杠、稳固脚台', '双脚搭在身前支撑台上。在引体过程中用腿辅助，把下巴拉过横杠，再控制下放。'),
  Exercise.step(_pull, 4, '半引体向上', '稳固横杠', '从肘部弯到约直角的位置开始，把下巴拉过横杠，再回到半程起点。'),
  Exercise.step(
      _pull, 5, '标准引体向上', '稳固横杠', '由双手悬垂开始，稳定肩部，把下巴拉过横杠，随后控制身体下放至起点。'),
  Exercise.step(_pull, 6, '窄距引体向上', '稳固横杠', '两手靠拢握杠，保持身体稳定，屈肘上拉并缓慢下放。'),
  Exercise.step(
      _pull, 7, '偏重引体向上', '稳固横杠', '主力手握杠，辅助手握住主力侧手腕。靠主力侧完成上拉与下放，完成后换手。',
      perSide: true),
  Exercise.step(_pull, 8, '单臂半引体向上', '稳固横杠', '单手握杠，从肘部弯曲的半程位置开始，拉到下巴过杠后回到起点。',
      perSide: true),
  Exercise.step(
      _pull, 9, '单臂辅助引体向上', '稳固横杠、毛巾', '主力手握杠，另一手握住搭在杠上的毛巾较低处辅助。用主力侧控制上拉和下降。',
      perSide: true),
  Exercise.step(
      _pull, 10, '单臂引体向上', '稳固横杠', '单手从悬垂位置拉起身体，达到下巴过杠的高度后控制下放。两侧分别练习。',
      perSide: true),
];

const _legSteps = [
  Exercise.step(_leg, 1, '坐姿屈膝', '稳固长凳', '坐在凳边，双手支撑，上身稍后倾。收膝靠近躯干，再控制双腿向前伸出。'),
  Exercise.step(_leg, 2, '平卧抬膝', '地面或训练垫', '仰卧屈膝并保持膝角，双膝抬向躯干，再慢慢把脚放低。'),
  Exercise.step(_leg, 3, '平卧屈举腿', '地面或训练垫', '仰卧，双腿保持略弯。以髋部为转轴把腿举起，保持膝角，控制下降。'),
  Exercise.step(_leg, 4, '平卧蛙举腿', '地面或训练垫', '仰卧屈腿举起，在上方伸直双腿，再维持直腿慢慢下放。'),
  Exercise.step(_leg, 5, '平卧直举腿', '地面或训练垫', '仰卧并拢双腿，保持伸直将腿举至接近垂直，然后有控制地降下。'),
  Exercise.step(_leg, 6, '悬垂屈膝', '稳固横杠', '双手悬垂，稳定躯干。屈膝把大腿抬起，再慢慢放下，减少身体摆动。'),
  Exercise.step(
      _leg, 7, '悬垂屈举腿', '稳固横杠', '悬垂时让膝盖保持小幅弯曲。由髋部带动双腿前举至接近水平，随后控制下降。'),
  Exercise.step(_leg, 8, '悬垂蛙举腿', '稳固横杠', '悬垂屈膝举腿，到上方后伸直双腿，用直腿完成下放。'),
  Exercise.step(
      _leg, 9, '悬垂半举腿', '稳固横杠', '伸直双腿并抬到与地面成约 45°，从这里举到水平，再控制降回半程起点。'),
  Exercise.step(_leg, 10, '悬垂直举腿', '稳固横杠', '从自然悬垂开始，双腿并拢伸直，举至接近水平，再控制放回垂直起点。'),
];

const _bridgeSteps = [
  Exercise.step(
      _bridge, 1, '短桥', '地面或训练垫', '仰卧屈膝，双脚踏地。收紧臀部，把髋抬到肩、髋、膝接近一线，再放下。'),
  Exercise.step(_bridge, 2, '直桥', '地面', '直腿坐地，双手在髋旁撑地。抬起髋部，让身体从肩到脚跟接近直线，再坐回。'),
  Exercise.step(
      _bridge, 3, '高低桥', '稳固长凳', '用长凳抬高上半身支点，双脚着地。双手撑住凳面，把躯干推起成拱，再下放。'),
  Exercise.step(
      _bridge, 4, '顶桥', '地面或训练垫', '仰卧屈膝，双手放在头部两侧。以手脚发力抬成桥，慢慢降到头顶轻触的位置。'),
  Exercise.step(
      _bridge, 5, '半桥', '地面、篮球或足球', '双手双脚撑地，从腰部轻触球的位置推起成桥，再控制降到球的位置。'),
  Exercise.step(
      _bridge, 6, '标准桥', '地面或训练垫', '从仰卧屈膝开始，双手撑在头旁，以双手双脚把躯干推起成桥，缓慢回到地面。'),
  Exercise.step(_bridge, 7, '下行桥', '稳固墙面', '背向墙站立并向后伸展，双手交替沿墙下移至桥位，再有控制地回到地面。'),
  Exercise.step(_bridge, 8, '上行桥', '稳固墙面', '借墙下行进入桥位，再用手沿墙向上移动，直到重新站起。'),
  Exercise.step(_bridge, 9, '合桥', '平整地面', '从站姿后弯，控制双手落地进入完整桥，再缓慢降到地面。'),
  Exercise.step(_bridge, 10, '铁板桥', '平整地面', '从站姿后弯到双手落地成桥，再将重心带向双脚，有控制地回到站姿。'),
];

const _handstandSteps = [
  Exercise.step(
      _handstand, 1, '靠墙顶立', '稳固墙面、训练垫', '头顶与双手构成三点支撑，靠墙建立倒立姿势。保持平衡，按维持时间记录。',
      measure: Measure.seconds),
  Exercise.step(
      _handstand, 2, '乌鸦式', '地面或训练垫', '双手撑地，将膝部靠在上臂。缓缓把重心移到手掌上，双脚离地后保持平衡。',
      measure: Measure.seconds),
  Exercise.step(
      _handstand, 3, '靠墙倒立', '稳固墙面', '双手撑地、双臂伸直，脚跟轻靠墙面。保持肩部向上支撑，按维持时间记录。',
      measure: Measure.seconds),
  Exercise.step(_handstand, 4, '半倒立撑', '稳固墙面', '从靠墙倒立开始，屈肘有控制地下降到半程，再伸臂推回。'),
  Exercise.step(
      _handstand, 5, '标准倒立撑', '稳固墙面', '保持双手支撑、脚跟靠墙，慢慢屈肘至头部接近地面，然后推回伸臂姿势。'),
  Exercise.step(_handstand, 6, '窄距倒立撑', '稳固墙面', '在靠墙倒立中将双手靠近，控制头部下降与伸肘推回。'),
  Exercise.step(_handstand, 7, '偏重倒立撑', '稳固墙面、可控的球',
      '在靠墙倒立中一手撑地、一手撑球。稳住球和双肩，控制下降与推起，完成后换侧。',
      perSide: true),
  Exercise.step(
      _handstand, 8, '单臂半倒立撑', '稳固墙面', '靠墙将重心移到一只手上，在上半程屈肘并推回。两侧分别练习。',
      perSide: true),
  Exercise.step(_handstand, 9, '杠杆倒立撑', '稳固墙面',
      '靠墙倒立，主力手以手掌支撑，辅助臂向视线前方伸展、以手背接触地面，控制下放和推起。',
      perSide: true),
  Exercise.step(_handstand, 10, '单臂倒立撑', '稳固墙面', '靠墙单手支撑，控制完整下放，再用同侧手臂推回伸展位置。',
      perSide: true),
];

const _dip = Exercise.variant(
    'dip', _push, '屈臂撑', '双杠', '双手撑起身体，屈肘下降，再伸臂回到支撑位。两章介绍的是同一动作。',
    alsoIn: _pull);

const _pushVariants = [
  VariantEntry.exercise(_dip),
  VariantEntry.chapter(_handstand),
  VariantEntry.exercise(Exercise.variant(
      'decline-push', _push, '下斜俯卧撑', '稳固脚台', '双脚架高，双手撑地，保持躯干稳定并完成俯卧撑。')),
  VariantEntry.exercise(Exercise.variant(
      'wide-push', _push, '宽距俯卧撑', '地面', '手距宽于肩部，以宽支撑位完成下放与推起。')),
  VariantEntry.exercise(Exercise.variant(
      'superman-push', _push, '超人俯卧撑', '地面', '双手放在身体前方较远的位置，以长支撑姿势做俯卧撑。')),
  VariantEntry.exercise(Exercise.variant(
      'lizard-push', _push, '蜥蜴俯卧撑', '地面', '用减少支撑点的方式改变俯卧撑难度，可从双脚叠放开始，左右交替练习。',
      perSide: true)),
  VariantEntry.exercise(Exercise.variant('plyo-push', _push, '弹震式俯卧撑', '地面',
      '从俯卧撑底部快速推起，让双手短暂离地，再控制落地。击掌是书中列举的练法之一。')),
  VariantEntry.exercise(Exercise.variant(
      'stretch-push', _push, '拉伸俯卧撑', '两侧稳固支撑', '双手架高，让胸部能下沉到双手所在平面以下，再推回。')),
  VariantEntry.exercise(Exercise.variant('jackknife-push', _push, '折刀俯卧撑', '地面',
      '由髋部抬高的姿势开始，上身沿弧线向前下方移动，再回到起始位置。')),
  VariantEntry.exercise(Exercise.variant(
      'dive-bomber', _push, '俯冲轰炸机', '地面', '进入前移的俯冲位置后，反向屈肘沿原路线退回，让往返都包含推撑。')),
  VariantEntry.exercise(Exercise.variant(
      'military-push', _push, '军体俯卧撑', '地面', '保持折髋姿势，让肩部随屈伸肘上下移动，髋部始终抬高。')),
  VariantEntry.exercise(Exercise.variant('elbow-lever', _push, '水平俯卧撑',
      '地面或稳固支撑面', '屈肘托住躯干，身体前倾并让双脚离开支撑面，记录水平保持时间。',
      measure: Measure.seconds)),
  VariantEntry.exercise(Exercise.variant('incline-tiger-bend', _push, '下沉臂屈伸',
      '稳固台面或墙', '双手靠稳固支点，肩部相对固定，靠屈肘与伸肘让身体前后移动。')),
  VariantEntry.exercise(Exercise.variant('maltese-push', _push, '马耳他俯卧撑', '地面',
      '体操进阶动作。双手放宽并靠近髋线，以不同于标准俯卧撑的支点做推撑。')),
];

const _squatVariants = [
  VariantEntry.exercise(Exercise.variant(
      'lunge', _squat, '弓步', '平整地面', '一脚向前迈步，屈两侧膝盖下降，再推回站姿。记录每侧的完成次数。',
      perSide: true)),
  VariantEntry.exercise(Exercise.variant('elevated-lunge', _squat, '弓步压腿',
      '稳固台阶', '把前脚放上台阶，重心移向前腿并控制屈膝，再用前腿发力回到起点。',
      perSide: true)),
  VariantEntry.exercise(Exercise.variant(
      'sissy-squat', _squat, '柔式深蹲', '稳固扶手', '扶住支撑物，踮起脚跟并让躯干略后倾，保持髋部伸展完成屈伸膝。')),
  VariantEntry.exercise(Exercise.variant(
      'hindu-squat', _squat, '印度深蹲', '平整地面', '随着屈膝下蹲抬起脚跟，站起时放回脚跟，手臂摆动帮助保持节奏。')),
  VariantEntry.exercise(Exercise.variant('plyo-jump', _squat, '弹震式跳跃',
      '平整地面；跳箱版本需稳固跳箱', '书中将深蹲跳、跳箱子等爆发式起跳归在这里。每次落地后先稳住重心。')),
  VariantEntry.exercise(Exercise.variant('uphill-sprint', _squat, '楼梯冲刺跑／山坡冲刺跑',
      '空旷、安全的上坡路段或楼梯', '在固定的上坡路段做短距离冲刺。此条目按每组用时记录。',
      measure: Measure.seconds)),
  VariantEntry.exercise(Exercise.variant('car-push', _squat, '推汽车',
      '受控训练场地、车辆及伙伴', '书中列举的阻力推进练习，通过双腿持续蹬地推动负载。记录推进时间。',
      measure: Measure.seconds)),
  VariantEntry.exercise(Exercise.variant('fireman-sprint', _squat, '消防员冲刺跑',
      '受控训练场地、训练伙伴', '书中列举的负重跑进阶练习，采用消防员扛抱姿势负重。此条目按每组用时记录。',
      measure: Measure.seconds)),
];

const _pullVariants = [
  VariantEntry.exercise(_dip),
  VariantEntry.exercise(Exercise.variant('sentinel-pull', _pull, '哨兵引体向上',
      '稳固横杠', '一次连续动作中由爆发上拉过渡到杠上撑起，完成后控制回落。')),
  VariantEntry.exercise(Exercise.variant('supine-elbow-pull', _pull, '仰卧肘撑',
      '地面或肘垫', '仰卧，以两肘和脚跟作支点，把绷直的躯干顶离地面，再缓慢放下。')),
  VariantEntry.exercise(Exercise.variant(
      'bar-pull', _pull, '拉栏杆', '稳固竖杆', '利用竖杆做静力拉撑。书中在此条目介绍了绿巨人式、拉弓式和十字架式。',
      measure: Measure.seconds)),
];

const _legVariants = [
  VariantEntry.exercise(
      Exercise.variant('sit-up', _leg, '仰卧起坐', '地面或训练垫', '由仰卧屈膝开始，坐起后控制躯干还原。')),
  VariantEntry.exercise(Exercise.variant('janda-sit-up', _leg, '扬达仰卧起坐',
      '训练垫、训练伙伴或小腿固定装置', '屈膝仰卧，向后拉小腿产生张力，同时控制上身坐起。')),
  VariantEntry.exercise(Exercise.variant('decline-sit-up', _leg, '下斜仰卧起坐',
      '稳固下斜板', '将双脚固定在斜板高端，在头低脚高的位置完成起坐和还原。')),
  VariantEntry.exercise(Exercise.variant(
      'roman-chair-sit-up', _leg, '罗马椅仰卧起坐', '罗马椅', '固定腿部，由坐姿控制躯干后仰，再回到起始位置。')),
  VariantEntry.exercise(Exercise.variant(
      'twisting-sit-up', _leg, '转体仰卧起坐', '地面或训练垫', '起坐时交替向对侧膝盖方向转体，再有控制地回到仰卧。',
      perSide: true)),
  VariantEntry.exercise(Exercise.variant(
      'russian-twist', _leg, '俄式转体', '稳固座位，可选适量负重', '上半身维持后倾，用躯干带动双手左右转动。',
      perSide: true)),
  VariantEntry.exercise(Exercise.variant(
      'l-sit', _leg, '直角式', '地面或稳固支撑把手', '以双手下压撑起身体，将并拢的双腿维持在躯干前方。',
      measure: Measure.seconds)),
  VariantEntry.exercise(Exercise.variant('ball-drill', _leg, '健身球锻炼',
      '可投接的球、墙面或伙伴', '此处指投球与接球练习，用躯干稳定身体并控制每次接球。')),
  VariantEntry.exercise(Exercise.variant(
      'side-leg-raise', _leg, '侧抬腿', '地面或训练垫', '侧卧伸直双腿，控制上侧腿抬起和下降，再换边。',
      perSide: true)),
  VariantEntry.exercise(Exercise.variant(
      'twisting-leg-raise', _leg, '转体举腿', '稳固横杠', '悬垂举腿，在顶端向一侧转动骨盆。控制还原后交替换侧。',
      perSide: true)),
];

const _bridgeVariants = [
  VariantEntry.exercise(Exercise.variant(
      'bow-pose', _bridge, '弓式', '训练垫', '俯卧屈膝，双手向后抓脚踝，使胸部与大腿抬起并保持。',
      measure: Measure.seconds)),
  VariantEntry.exercise(Exercise.variant(
      'camel-pose', _bridge, '骆驼式', '训练垫', '由跪姿向后伸展躯干，手向足跟方向寻找支撑，维持姿势。',
      measure: Measure.seconds)),
  VariantEntry.exercise(Exercise.variant('lizard-bridge', _bridge, '蜥蜴桥',
      '平整地面', '从桥位抬起一侧手臂和对侧腿，同时维持平衡。按抬起的手臂所在侧记录。',
      measure: Measure.seconds, perSide: true)),
  VariantEntry.exercise(Exercise.variant('back-extension', _bridge, '山羊挺身',
      '挺身凳或稳固高台、腿部固定装置', '固定下肢、让躯干悬空，以髋部为轴把上身抬至与腿接近一线，再慢慢放下。')),
  VariantEntry.exercise(Exercise.variant('prone-leg-raise', _bridge, '俯卧抬腿',
      '稳固长凳或高台', '在台面支撑上身，让双腿悬空，以髋部为轴抬起双腿，再控制下放。')),
  VariantEntry.exercise(Exercise.variant(
      'prone-extension', _bridge, '俯卧挺身', '训练垫', '俯卧后主动抬起胸部和腿，短暂停留再缓慢放回地面。')),
  VariantEntry.exercise(Exercise.variant('back-handspring', _bridge, '后手翻',
      '体操场地、训练垫', '体操进阶动作。身体向后翻转，经短暂的手部支撑后回到双脚落地。')),
];

const _handstandVariants = [
  VariantEntry.exercise(Exercise.variant('marion-push', _handstand, '马里恩俯卧撑',
      '稳固脚台或墙面', '从下斜俯卧撑开始逐渐抬高脚部支点，增加肩部承担的负荷。')),
  VariantEntry.exercise(Exercise.variant('isometric-press', _handstand, '静力推举',
      '稳固且固定的上方支点', '双手向上抵住固定支点持续施力，按保持时间记录。',
      measure: Measure.seconds)),
  VariantEntry.exercise(Exercise.variant(
      'windmill', _handstand, '风车', '开阔空间', '通过连续的手臂绕环练习肩部，可依书中方向组合变化。')),
  VariantEntry.exercise(Exercise.variant('handstand-walk', _handstand, '倒立行走',
      '开阔、平整的体操场地', '由自由倒立出发，先稳定平衡，再交替移动双手。每次移动一只手记一步。',
      measure: Measure.steps)),
  VariantEntry.exercise(Exercise.variant('handstand-tiger-bend', _handstand,
      '倒立臂屈伸', '体操场地、训练垫', '体操进阶动作。在倒立中屈肘使前臂接近支撑面，再伸肘恢复手掌支撑。')),
];
