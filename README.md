# 六艺训练

《囚徒健身》第一卷的 Android 离线动作库。60 个主线动作支持分阶段语音跟练。主线与 46 个章末变式都配有可放大的灰阶解剖图例，可手动记组。图例用红色标出发力重点。

## 安装到手机

将维护者提供的签名 APK 复制到 Android 6.0 或更新版本的手机，用文件管理器打开并安装。若系统询问安装权限，按手机提示操作。也可以从源码构建安装包。[GitHub 发布页](https://github.com/Tan3Stone/excerciseapp/releases) · [构建与签名](docs/RELEASING.md)

训练记录存放在手机本地。更新时直接安装同一签名的新版本即可保留记录，卸载会清除本机记录。

## 跟练

1. 在动作详情点图例可放大查看。在主线动作详情点「开始跟练」，章末变式可点「记录一组」。
2. 设置组数、每组目标和休息时间。动态动作可选 0.8×、1.0× 或 1.2×，静态保持由「已就位」开始。中文短口令可静音，切后台或锁屏时会暂停跟练。
3. 每组结束后确认或修改实际完成量。单侧动作分别记左右侧。每次跟练在历史中显示目标、节奏和各组的实际完成量。

标准俯卧撑采用下放 2 秒、停顿 1 秒、推起 2 秒的节奏。下放时吸气，推起时呼气。[作者的节奏说明](https://www.dragondoor.com/pdf/convict_conditioning_super_faq.pdf) · [ACE 俯卧撑动作与呼吸说明](https://www.acefitness.org/resources/everyone/exercise-library/41/push-up/)

## 动作索引

采用谷红岩译本第 5 至 10 章的六艺十式，另收录章末变式。48 个变式入口对应 46 个扩展条目。「屈臂撑」共用记录，俯卧撑章的「倒立撑」入口跳到第十章。[中文版书目与目录](https://e.dangdang.com/products/1900552394.html)

分解图由 Flutter 在手机上绘制。普通话合成口令以音频片段随 APK 打包，可以断网跟练。[分解图维护说明](assets/illustrations/README.md) · [语音维护说明](docs/DEVELOPMENT.md#普通话口令)

## 参与开发

- [开发文档](docs/DEVELOPMENT.md)包含环境配置、代码入口、本地数据和资源维护方式。
- [测试文档](docs/TESTING.md)包含自动检查及 Android 回归用例。
- [发布文档](docs/RELEASING.md)包含同签名升级、APK 校验和发布记录。
- [贡献指南](CONTRIBUTING.md)介绍问题反馈和变更提交。
- [更新日志](CHANGELOG.md)记录各版本变化。
