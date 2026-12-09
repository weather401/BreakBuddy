# 牛马的一天 的 macOS 站外分发

## 安装方式

面向用户的下载是带公证凭据的 牛马的一天 ZIP。下载、解压，把 牛马的一天 拖到「应用程序」，然后打开。启动后从菜单栏的橙色爪印打开设置。更新时先从菜单栏退出旧版，再将新版放入「应用程序」替换。应用包支持 macOS 13 起，当前构建包含 Apple Silicon 与 Intel 架构。Intel 实机启动仍需验收。

## 构建与分发

在开发 Mac 安装 Godot 4.7、对应的 macOS 导出模板和 Xcode。公开分发由 Apple Developer ID Application 签名及 Apple 公证完成。证书和可用私钥位于构建 Mac 的钥匙串。notarytool 使用已配置的 Xcode 钥匙串凭据配置名。

1. 运行 `./devflow release-check`，核对构建环境和可用签名身份。
2. 运行 `./devflow build-macos --release`。这是 Godot 正式模板生成的本地候选应用。
3. 运行 `./devflow sign-direct "路径/Another Day of the Grind.app"`。多于一个签名身份时，传入 `--identity SHA-1`。会创建独立签名副本，先签扩展再签主程序，并启用 Hardened Runtime。
4. 运行 `./devflow notarize-direct "签名副本路径/Another Day of the Grind.app" --notary-profile 配置名`。此命令会把用于公证的 ZIP 上传给 Apple，然后按记录的提交 ID 查询。Apple 接收后会给应用附上凭据并重新打包。
5. 公开下载文件是 `Another_Day_of_the_Grind_版本_macOS.zip` 和旁边的 SHA-256 文件。流程会解包核查签名、凭据和 Gatekeeper。发布前用浏览器下载最终 ZIP，在未安装过牛马的一天的 Mac 上验收首次打开和登录项。

本机试用的 `./devflow package-macos` 生成本地验签 ZIP。网站的下载版本应使用第 4 步的产物。流程不自动发布到网站，也不加入登录项。应用的登录项仅在用户主动打开时向系统注册。

参考资料

- [Apple Developer ID](https://developer.apple.com/developer-id/)
- [Apple 公证文档](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution)
