# 动作分解图

主线动作和章末变式共用原创解剖人物。画面采用浅底、灰阶明暗、细线轮廓和深色器材。红色示意该动作的发力重点，较远侧肢体用偏深的灰阶表示。点缩略图可以放大查看。

## 调整图例

1. 主线画面按分类与式序排列，图序与跟练表的 `poses` 一致。变式用动作 ID 索引，每一帧把画面与标题放在一起。双章共用动作只维护一份数据。[主线图稿](../../lib/guide_poses.dart) · [变式图稿](../../lib/variant_poses.dart) · [跟练阶段表](../../lib/movement_guide.dart)
2. 共用 360×244 坐标系和基准地线。核对支撑手掌、脚、膝盖与器材的接触位置。画对比图时对齐机位、器材和固定支点，让关节变化可辨认。[场景与器材绘制](../../lib/guide_art.dart)
3. 共用人物按关节位置绘制轮廓与肌肉线条。核对动作对应的红色肌群，特别是与同系列主线不同的变式，例如侧抬腿突出髋外侧。[解剖人物与肌群](../../lib/guide_anatomy.dart)
4. 从小屏详情打开每张图再放大。检查动作标题、运动方向、器材遮挡以及单侧镜像。对照动作要点逐帧检查。[图例测试](../../docs/TESTING.md)

## 参考项目

- `hasaneyldrm/exercises-dataset` 是本版灰阶解剖人物与红色肌群的视觉参考。该项目的缩略图和动画属于 Gym visual，并适用单独的媒体授权。六艺训练使用自行绘制的轮廓、肌肉和器材。[Exercises Dataset 素材说明](https://github.com/hasaneyldrm/exercises-dataset/blob/main/NOTICE.md)
- openGym 的动作媒体同样由 Gym visual 授权，在该项目中有单独的媒体说明。[openGym 媒体说明](https://github.com/DuarteSantos8/openGym/blob/main/catalogue/media/NOTICE.md)
