# Android 发布文档

## 构建升级包

1. 按[测试文档](TESTING.md)检查本次变更，并更新 `pubspec.yaml` 中的版本和构建号。构建号必须大于上一个面向用户的 APK。
2. 正式更新使用既有发布密钥，应用 ID 保持 `app.liuya.liuya_training`。在本机创建 `android/key.properties`，填入密钥库位置和签名字段。`storeFile` 支持绝对路径，也可用相对 `android/` 的路径。

   ```properties
   storeFile=/path/to/release-key.jks
   storePassword=<keystore password>
   keyAlias=<release key alias>
   keyPassword=<key password>
   ```

   Windows 的路径可用正斜杠。将配置和密钥库保存在受控私有位置，密钥遗失会影响已安装用户的后续升级。[Flutter 签名说明](https://docs.flutter.dev/deployment/android)

3. 构建并检查签名。

   ```sh
   flutter build apk --release
   apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
   ```

   `apksigner` 位于 Android SDK 的 `build-tools/<版本>`。确认新、旧包打印的签名证书 SHA-256 指纹一致。用 `sha256sum` 或 PowerShell 的 `Get-FileHash -Algorithm SHA256` 生成要随包公布的文件摘要。

## 覆盖安装验收

在已装旧版并有测试记录的设备上，用同签名 APK 直接覆盖安装。

```sh
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

检查 App 能启动、旧训练记录可编辑，以及飞机模式下查看图例和跟练均可使用。卸载会清掉设备上的本地训练数据。

## 发布记录

将通过验收的 APK 命名为 `liuyi-training-<版本>.apk`，例如 `liuyi-training-1.2.1.apk`。在对应的源码提交上创建带注释的 Git 标签。标签使用 `v` 加发布版本，例如 `v1.2.1`。

```sh
git tag -a v1.2.1 -m "Liuyi Training 1.2.1"
git push origin refs/tags/v1.2.1
```

在 GitHub 发布页选择对应标签，填写更新内容、Android 最低版本、APK 的 SHA-256 与实测结果，再附上签名 APK。[更新日志](../CHANGELOG.md) · [GitHub 版本标签](https://github.com/Tan3Stone/excerciseapp/tags) · [GitHub 发布页](https://github.com/Tan3Stone/excerciseapp/releases)
