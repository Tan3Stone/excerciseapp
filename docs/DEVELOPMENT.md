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
| 按动作汇总与详情指标 | [training_log.dart](../lib/training_log.dart) · [exercise_stats.dart](../lib/exercise_stats.dart) |
| 今日分类标记和按日期热力图 | [library_page.dart](../lib/library_page.dart) · [history_page.dart](../lib/history_page.dart) · [training_heatmap.dart](../lib/training_heatmap.dart) |
| Android 音频与屏幕常亮 | [MainActivity.kt](../android/app/src/main/kotlin/app/liuya/liuya_training/MainActivity.kt) |

## 动作和跟练

六类主线各十式。主线 ID 由分类和两位式序组成，例如标准俯卧撑为 `push-05`。变式用独立 ID，例如两章共用的屈臂撑为 `dip`。记录引用这些 ID，改名称或分类展示时保留已发布的 ID。

主线跟练把每一阶段关联到姿势下标、呼吸、时长和口令。状态控制器统一驱动画面和次数。动态阶段随速度设定变化，静态保持和休息按真实秒数计时。变式详情从变式图稿读取标题和姿势，训练量通过手动记录保存。[图例维护](../assets/illustrations/README.md)

## 本地数据

`training.sqlite` 位于 App 本地数据库目录。当前库版本为 2。

- `training_sets` 保存动作 ID、记录时间和实际量。普通动作使用总量，单侧动作使用左右值。
- `guide_sessions` 保存跟练目标、组数、速度与休息。确认一组后，对应 `training_sets` 行通过 `session_id` 和 `group_number` 关联批次。唯一索引保证每批次的一组只保存一次。
- 1.0 的库升级到 2 时保留已有行，补充跟练表和关联列。需要改表时在迁移中处理已有数据库，并在测试中用旧结构验证升级与编辑。
- `TrainingLog.statsFor` 按动作 ID 汇总现有历史。每次跟练以批次为单位，跨日也只算一次。同一动作同一天的手动记录合并为一次训练。没有保存组的批次不计入。每次新增、编辑或删除组时，统计缓存失效。单侧量按左右实做相加，缺一侧时该侧计零。单位来自 `Exercise.measure`。

### 每日统计

首页和热力图共用 `TrainingLog.history`。手动组按本地记录日归类，跟练组按批次开始日归类。`DayTotals.groups` 计算实际保存的组数，`trainedFamiliesOn` 取当日动作所属的分类，包含 `alsoIn` 的共用入口。未保存的批次没有组，不计入。增删改后清除历史与动作统计缓存，数据库仍为 v2。

`main.dart` 在本地午夜和应用回到前台时检查日期。热力图按自然日起算，近一年包含今天和之前 364 天，选当年时截止到今天。`training_heatmap.dart` 的 `_levels` 定义组数区间与色阶，图例使用同一份配置。各档只表示组数，不代表训练强度或达标要求。

## 普通话口令

Android 通过 `liuya/guide` 和 SoundPool 播放 `res/raw/guide_<音色>_<口令编号>.wav`，编号来自 `GuideVoice` 的小写标识。温和女声对应 `warm`，沉稳男声对应 `calm`。Android 私有偏好设置保存 `guide_coach`，各动作共用。只预加载当前动作需要的口令。跟练速度改变动作阶段时长，语音维持原音高和语速。

试听仅播放一轮当前动作的口令。换音色、换速度、开始跟练、切后台和离开页面都会停止试听。动态动作由 `GuideVoice.forRep` 选择同义口令。静态保持时长为一秒时播「稳住」，休息不足三秒时播「休息」。

### 更新口令

正式构建直接使用仓库中的 WAV。重制语音时在电脑上用 [Qwen3-TTS 1.7B CustomVoice](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice) 的 Vivian 和 Ryan 预设合成。无需上传声音、训练记录或下载模型到手机。

1. 使用 Python 3.12 虚拟环境。将模型和它的 `speech_tokenizer` 子目录放在 `local/coach/model/`，选好的录音放在 `local/coach/takes/`。`local/` 不提交到 Git，请单独备份。只有可重新生成的试听文件放在 `build/`，以免清理构建时丢失原始素材。

   ```sh
   python -m pip install torch==2.9.1 torchaudio==2.9.1 qwen-tts==0.1.1 "gradio<6" numpy scipy pyloudnorm soundfile
   python tools/generate_guide_voice.py --model-dir local/coach/model --takes local/coach/takes --output build/voice-preview
   ```

2. 逐句听校。短句可按一整次动作连读，再沿停顿分切。例如「来，吸气下放，呼气推起」去掉开头的「来」，分成 `lower` 和 `press`。用选好的 24 kHz 单声道 WAV 替换 `--takes` 目录里同名的初稿。发布音频经过选段，重新合成的结果会有差异。
3. 已备齐全部片段时只需安装 `numpy scipy pyloudnorm soundfile`，运行下列命令进行首尾留白、淡入淡出与响度处理。用 `--coach warm` 或 `--coach calm` 可只处理一套。

   ```sh
   python tools/generate_guide_voice.py --takes local/coach/takes --output build/voice-preview
   ```

4. 将试听通过的 WAV 复制到 `android/app/src/main/res/raw`，执行 `flutter test test/guided_workout_test.dart`。在 1.2× 下确认口令完整，尤其注意「稳住」「停一下」「伸直」。在离线设备核对动作、呼吸、换侧和静音。
