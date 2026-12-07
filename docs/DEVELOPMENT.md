# 开发文档

## 环境与本地运行

项目在 Flutter 3.24.5（Dart 3.5.4）、JDK 21、Android SDK 34 和 Android NDK 26.1.10909125 下构建。Gradle 使用仓库中的 8.7 Wrapper。调试可用 Android 6.0（API 23）或以上的设备，或 Android 模拟器。

```sh
git clone https://github.com/Tan3Stone/excerciseapp.git
cd excerciseapp
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

连接多个设备时用 `flutter run -d <设备编号>`。调试构建使用本机调试签名，正式升级走发布流程。[测试文档](TESTING.md) · [签名与发布](RELEASING.md)

## 代码入口

| 修改内容 | 代码 |
| --- | --- |
| 应用启动、离线数据库加载与底部导航 | [main.dart](../lib/main.dart) |
| 动作分类、变式、单位和稳定编号 | [catalog.dart](../lib/catalog.dart) · [catalog_content.dart](../lib/catalog_content.dart) |
| 分类、搜索、动作详情和放大图 | [library_page.dart](../lib/library_page.dart) · [exercise_page.dart](../lib/exercise_page.dart) |
| 主线姿势、呼吸、时长和口令 | [movement_guide.dart](../lib/movement_guide.dart) · [guide_poses.dart](../lib/guide_poses.dart) |
| 章末变式姿势、场景和共用解剖人物 | [variant_poses.dart](../lib/variant_poses.dart) · [guide_art.dart](../lib/guide_art.dart) · [guide_anatomy.dart](../lib/guide_anatomy.dart) |
| 跟练设置、生命周期与阶段切换 | [guided_page.dart](../lib/guided_page.dart) · [guided_controller.dart](../lib/guided_controller.dart) |
| SQLite、本地记录与历史编辑 | [training_log.dart](../lib/training_log.dart) · [record_editor.dart](../lib/record_editor.dart) · [history_page.dart](../lib/history_page.dart) |
| Android 音频与屏幕常亮 | [MainActivity.kt](../android/app/src/main/kotlin/app/liuya/liuya_training/MainActivity.kt) |

## 动作和跟练

六类主线各十式。主线 ID 由分类和两位式序组成，例如标准俯卧撑为 `push-05`。变式用独立 ID，例如两章共用的屈臂撑为 `dip`。记录引用这些 ID，改名称或分类展示时保留已发布的 ID。

主线跟练把每一阶段关联到姿势下标、呼吸、时长和口令。状态控制器统一驱动画面和次数。动态阶段随速度设定变化，静态保持和休息按真实秒数计时。变式详情从变式图稿读取标题和姿势，训练量通过手动记录保存。[图例维护](../assets/illustrations/README.md)

## 本地数据

`training.sqlite` 位于 App 本地数据库目录。当前库版本为 2。

- `training_sets` 保存动作 ID、记录时间和实际量。普通动作使用总量，单侧动作使用左右值。
- `guide_sessions` 保存跟练目标、组数、速度与休息。确认一组后，对应 `training_sets` 行通过 `session_id` 和 `group_number` 关联批次。唯一索引保证每批次的一组只保存一次。
- 1.0 的库升级到 2 时保留已有行，补充跟练表和关联列。需要改表时在迁移中处理已有数据库，并在测试中用旧结构验证升级与编辑。

## 普通话口令

Android 从 `res/raw/guide_<口令编号>.wav` 加载中文口令，资源名使用 `GuideVoice` 枚举的小写标识。播放由 `liuya/guide` 通道控制，暂停或切后台时清除当前与待播口令。三档速度下的语音采用同一个音高和语速，动作阶段按设置计时。

1. 使用 Python 3.12，新建一个本地虚拟环境并安装生成工具。
   ```sh
   python -m pip install sherpa-onnx==1.12.40 numpy
   ```
2. 下载并解压 sherpa-onnx 的 `kokoro-int8-multi-lang-v1_1.tar.bz2` 到 `build/voice-model`。[模型下载说明](https://k2-fsa.github.io/sherpa/onnx/tts/pretrained_models/kokoro.html)
3. 先把新片段输出到构建目录，试听所有口令。确认最短阶段的「稳住」和「伸膝」完整，再复制进 APK 资源目录。
   ```sh
   python tools/generate_guide_voice.py --model-dir build/voice-model/kokoro-int8-multi-lang-v1_1 --output build/voice-preview
   ```
4. 复制生成的 `guide_*.wav` 到 `android/app/src/main/res/raw`，执行 `flutter test test/guided_workout_test.dart`，在离线设备核对发音、组间切换和静音。

口令由 Kokoro-82M v1.1 zh 合成。模型按 Apache-2.0 发布，sherpa-onnx 用于开发阶段生成音频。手机安装包内随附成品 WAV。[Kokoro 模型与致谢](https://huggingface.co/hexgrad/Kokoro-82M-v1.1-zh) · [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx)
