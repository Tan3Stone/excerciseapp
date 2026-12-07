# 动作分解图

主线动作和章末变式共用原创教练形象，采用米白底、墨绿训练服和青柠色支点标记。较远侧的肢体使用较浅的墨绿色，地面与器材使用中性色。标题单独排版，点缩略图可以放大查看。

## 调整图例

1. 主线画面按分类与式序排列，图序与跟练表的 `poses` 一致。变式用动作 ID 索引，每一帧把画面与标题放在一起。双章共用动作只维护一份数据。[主线图稿](../../lib/guide_poses.dart) · [变式图稿](../../lib/variant_poses.dart) · [跟练阶段表](../../lib/movement_guide.dart)
2. 共用 360×244 坐标系和基准地线。核对支撑手掌、脚、膝盖与器材的接触位置。画对比图时对齐机位、器材和固定支点，让关节变化可辨认。[人物与器材绘制](../../lib/guide_art.dart)
3. 从小屏详情打开每张图再放大。检查动作标题、运动方向、器材遮挡以及单侧镜像。对照动作要点逐帧检查。[图例测试](../../docs/TESTING.md)

## 参考项目

- openGym 的练习库展示姿势和动画，其 Gym visual 媒体有独立授权。六艺训练采用原绘的动作、器材和人物图例。[openGym 的媒体授权说明](https://github.com/DuarteSantos8/openGym/blob/main/catalogue/media/NOTICE.md)
- RepDB 的 Exercise Dataset 提供动作数据和配图。免费版允许按条款在 App 中展示并署名，图库再分发与生成式改绘受限制。六艺训练借鉴用关键画面交代姿势和器材的展示方式。[RepDB 数据与图像许可](https://github.com/RepDB/exercise-dataset/blob/main/LICENSE-DATA.md)
