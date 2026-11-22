# 六艺训练

《囚徒健身》第一卷的离线动作库与语音跟练。60 个主线动作配有原创分解图，章末变式也可以查阅和手动记组。

## 安装到手机

将 1.1 安装包复制到 Android 6.0 或更新版本的手机，用文件管理器打开并安装。若系统询问安装权限，按手机提示操作。[六艺训练 1.1 APK](release/liuya-training-1.1.apk)

训练记录存放在手机本地。更新时直接安装同一签名的新版本即可保留记录，卸载会清除本机记录。

## 跟练

1. 在主线动作详情查看并放大分解图，点「开始跟练」。
2. 设置组数、每组目标和休息时间。动态动作可选 0.8×、1.0× 或 1.2×，静态保持由「已就位」开始。中文短口令可静音，切后台或锁屏时会暂停跟练。
3. 每组结束后确认或修改实际完成量。单侧动作分别记左右侧。每次跟练在历史中显示目标、节奏和各组的实际完成量。

标准俯卧撑采用下放 2 秒、停顿 1 秒、推起 2 秒的节奏。下放时吸气，推起时呼气。[作者的节奏说明](https://www.dragondoor.com/pdf/convict_conditioning_super_faq.pdf) · [ACE 俯卧撑动作与呼吸说明](https://www.acefitness.org/resources/everyone/exercise-library/41/push-up/)

## 动作索引

采用谷红岩译本第 5 至 10 章的六艺十式，另收录章末变式。48 个变式入口对应 46 个扩展条目。「屈臂撑」共用记录，俯卧撑章的「倒立撑」入口跳到第十章。[中文版书目与目录](https://e.dangdang.com/products/1900552394.html)

分解图由 Flutter 在手机上绘制。中文短口令随 APK 打包。更新口令文案后，可用 Windows 上的 Microsoft Huihui Desktop 语音重新生成音频。[分解图维护说明](assets/illustrations/README.md) · [口令生成脚本](tools/generate_guide_voice.ps1)

## 构建

使用 Flutter 3.24.5、JDK 21 和 Android SDK 34。

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

签名配置由本机的 `android/key.properties` 提供，包含 `storeFile`、`storePassword`、`keyAlias` 和 `keyPassword`。后续升级 APK 继续使用对应的签名密钥并提高构建号。保留该签名文件及密钥库的私有备份。[Flutter 安卓打包说明](https://docs.flutter.dev/deployment/android)
