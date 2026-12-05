# Husk_ZH

> **简体中文汉化版 ｜ 非官方分支**
>
> 上游项目：[**Leviidev/Husk**](https://github.com/Leviidev/Husk)（[Releases](https://github.com/Leviidev/Husk/releases) · [官网](https://itslevii.dev/husk) · [安装指南](https://itslevii.dev/docs/install)）
>
> 本仓库是上游的简体中文汉化分支：**功能与上游保持一致，只在显示文本上把界面完整汉化**。凡不涉及语言的问题，一律以上游仓库为准。

## 上游项目：Husk 是做什么的

Husk 让**安卓应用和游戏直接跑在 iPhone 上**。

添加一个 APK，点一下，它就全屏打开。Husk 有两条运行路径，对应资源库里的两类条目：

- **翻译层（Translation Layer）**——游戏自己的 64 位安卓代码直接跑在 iPhone 的处理器上，Husk 在周围替它扮演安卓：C 库、Java 调用、OpenGL ES（经 ANGLE）、Vulkan（经 MoltenVK）、声音、触摸与手柄。安卓不启动，所以游戏几秒就能进，游戏代码全程不被模拟。参见上游 [`docs/04-translation-layer.md`](https://github.com/Leviidev/Husk/blob/main/docs/04-translation-layer.md)。
- **模拟（Emulation）**——完整安卓系统（LineageOS）在 Husk 内的 QEMU 上启动，供翻译层暂时跑不动的应用使用，也可以当作一台安卓来用。iOS 不给应用 hypervisor，处理器只能模拟，因此比翻译层慢得多。参见上游 [`docs/00-architecture.md`](https://github.com/Leviidev/Husk/blob/main/docs/00-architecture.md)。

此外 Husk 还支持 **PS4 游戏**（iOS 17.4 及以上，加载伪造包与解压后的游戏文件夹）。

JIT 是前提：iOS 只允许「被调试的进程」运行自己写出的代码，而安卓应用的代码要在运行时编译。Husk 内置 StikJIT（iOS 26 及以上，不需要第二个 App，也不必连电脑；iOS 27 可直接在机内自助配对），也支持 StikDebug、TrollStore、越狱等其它开启方式。

## 这个分支做了什么：在上游基础上更完整的汉化

上游的界面文案几乎全部**硬编码在 Swift 源码里**，没有 `.xcstrings` 之类的本地化基建。上游虽然带了 `zh-Hans.lproj`，但它只能覆盖少数按 `LocalizedStringKey` 渲染的字面量（SwiftUI 里 `Text("…")` 这一类）；而这个 App 有大量文本是经由 `String` 类型的辅助视图、模型字段和数据流显示出来的——这些位置**根本不经过语言文件**，所以上游的中文界面里仍会残留成片的英文。

本分支的做法是**直接在源码层完成汉化**，把所有上屏文案一次性换成简体中文，覆盖范围包括：

- 主界面与导航：资源库、发现、下载、文件、商店、设置、账号、多任务窗口
- 设置的每一行标题与说明、各开关的完整页脚描述
- 首次启动引导，以及 JIT 配置全流程（本机配对 / 配对文件 / StikDebug / TrollStore / 越狱）的每一步文案
- FAQ 的全部问答正文
- 运行诊断与崩溃提示（`AppDiagnosis` 的所有标题与解释）、应用报告、存档与备份提示
- 启动动画的彩蛋文案与进度读数、安卓侧状态提示、安装与发送反馈
- 商店与 Google 登录相关提示、错误横幅、各类确认弹窗
- `Info.plist` 的用途描述字符串，以及 JIT 助手的扩展名

换句话说：**不只是补语言文件的词条，而是让界面上不再出现成句的英文。**

除此之外，本分支保留了两项便利改动：

- **内置开发者磁盘映像（DDI）**：上游的 StikJIT 会在首次配置时从 GitHub 现下 DDI（约 18 MB），网络受限时常见 `Failed to download Developer Disk Image` / TLS 报错。本分支在构建期把整份 `Xcode_iOS_DDI_Cryptex` 随 App 打包进 JIT 助手，首次运行自动铺进缓存，**挂载 DDI 全程离线**；构建流程会校验这 5 个文件与下载时逐字节一致。`Reset Developer Disk Image` 照常可用。
- **云端构建未签名 IPA**：`.github/workflows/build-ipa.yml` 在 GitHub Actions 上交叉编译并打包，产出未签名 `Husk.ipa` / `Husk.tipa`，用 SideStore / AltStore / TrollStore 自签安装。

## 安装

与上游一致：用惯用的侧载工具安装本仓库 Actions 产出的 `Husk.ipa`。IPA 未签名，需要用你自己的证书签名；安装时**保留 App 扩展**（JIT 助手与下载小组件都在扩展里）。

## 构建

```bash
git clone https://github.com/zrtnb6/Husk_ZH.git
cd Husk_ZH
./scripts/ci_build.sh build/Husk.ipa
```

需要 macOS + Xcode 27（Swift 6.4+，随仓库分发的 `StikJIT.xcframework` 由它构建）、meson / ninja / xcodegen、Rust 的 `aarch64-apple-ios` target，以及 Metal toolchain（Xcode 26 起需单独下载，安装要管理员权限：`sudo xcodebuild -downloadComponent MetalToolchain`）。直接跑 CI 更省事：推送 `main`，或在 Actions 页面手动触发。

**本仓库产出的 IPA 不含 PS4 层。** `libhuskps4.dylib` 由上游的两个私有仓库（Bachata-S4 的 `husk` 分支、husk-fex 的 `husk-fex` 分支）编译，公开环境拿不到；缺它时构建脚本会生成一份去掉该嵌入项的工程，App 照常构建，PS4 页面会显示「这个版本的 Husk 不含 PS4 层」。上游原版自带的 PS4 支持仍然存在于其发布的构建里。

## 上游同步

本分支的主线是「跟着上游走」：上游每次更新后，从上游最新 `main` 重新做一遍汉化，并整分支替换（历史里会有 `sync upstream` 一类提交）。因此：

- 反馈问题前，请先确认上游对应版本是否同样存在；
- 想要未汉化的原版、原版文档和完整上游提交历史，请直接去 [Leviidev/Husk](https://github.com/Leviidev/Husk)；
- 汉化用词、漏翻或错翻，欢迎在本仓库提 Issue 或 PR。

## 许可

沿用上游 **GPL-2.0-or-later**（见 [LICENSE](LICENSE)）。`src/` 下第三方组件各自保留原有许可，详见上游 [`docs/01-licensing.md`](https://github.com/Leviidev/Husk/blob/main/docs/01-licensing.md)。
