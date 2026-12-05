// SPDX-License-Identifier: GPL-2.0-or-later
import SwiftUI

/// Help: common problems and what to do about them, so a user stuck on JIT or on an app that will not open has an answer
/// without leaving Husk. A page in Settings (it was a tab of its own; four tabs read simpler than five).
struct FAQTab: View {
    @State private var query = ""

    private var sections: [FAQ.Section] {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return FAQ.sections }
        return FAQ.sections.compactMap { s in
            let items = s.items.filter { $0.question.localizedCaseInsensitiveContains(q) || $0.answer.localizedCaseInsensitiveContains(q) }
            return items.isEmpty ? nil : FAQ.Section(title: s.title, symbol: s.symbol, items: items)
        }
    }

    var body: some View {
            HuskPageList {
                ForEach(sections) { s in
                    Section {
                        ForEach(s.items) { item in FAQRow(item: item, expanded: !query.isEmpty) }
                    } header: {
                        Label(s.title, systemImage: s.symbol)
                    }
                }
                if sections.isEmpty {
                    Text("没有与“\(query)”匹配的内容。可打开“设置 › 关于 › 打开控制台”看看 Husk 在做什么。")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("帮助")
            .searchable(text: $query, prompt: "搜索问题")
    }
}

private struct FAQRow: View {
    let item: FAQ.Item
    var expanded: Bool
    @State private var open = false

    var body: some View {
        DisclosureGroup(isExpanded: Binding(get: { open || expanded }, set: { open = $0 })) {
            Text(.init(item.answer))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 4)
        } label: {
            Text(item.question).font(.body.weight(.medium))
        }
    }
}

enum FAQ {
    struct Item: Identifiable { let question: String; let answer: String; var id: String { question } }
    struct Section: Identifiable { let title: String; let symbol: String; let items: [Item]; var id: String { title } }

    static let sections: [Section] = [
        Section(title: "JIT", symbol: "bolt.fill", items: [
            Item(question: "JIT 是什么，Husk 为什么需要它？",
                 answer: "安卓应用和游戏在运行中编译，需要可写又可执行的内存。iOS 只允许在附加了调试器时这样做，开启 JIT 会临时附加一个调试器。没有 JIT，Husk 能显示资源库，但无法启动安卓或游戏。"),
            Item(question: "我该用哪种方式开启 JIT？",
                 answer: "• **iOS 27 or later:** Settings › JIT › Pair on this iPhone. No computer needed.\n"
                       + "• **iOS 26：** 用电脑做好的配对文件配合内置 StikJIT，外加 LocalDevVPN。\n"
                       + "• **更早的 iOS，或 Husk 跑在 LiveContainer 里：** 用 StikDebug 应用。\n"
                       + "• **用 TrollStore 安装的：** 用 TrollStore，并打开它的 URL Scheme 设置。\n"
                       + "• **用 Dopamine 越狱的：** 在越狱设置里为应用开启 JIT。"),
            Item(question: "StikJIT 提示连不上，或开启 JIT 失败",
                 answer: "1. 确认已安装并连接 **LocalDevVPN**，状态栏应出现 VPN 图标。"
                       + "2. Wi-Fi 必须开着，尽管数据不会离开你的 iPhone。\n"
                       + "3. **开发者模式** 必须开启（设置 › 隐私与安全性 › 开发者模式）。\n"
                       + "4. 第一次时，Husk 会下载 Apple 的开发者磁盘映像，可能要一分钟，请等它完成。\n"
                       + "5. 还是不行？把 LocalDevVPN 关一次再开，然后重新配对。"),
            Item(question: "开发者模式里没有“与 Husk 配对”",
                 answer: "先在 Husk 里点 **开始配对**，被询问时允许 **本地网络** 访问。之前拒绝了的话，到“设置 › 隐私与安全性 › 本地网络 › Husk”里打开。Wi-Fi 必须开着。开发者模式必须已启用——第一次启用会重启 iPhone。"),
            Item(question: "我的配对文件失效了",
                 answer: "iPhone 的信任设置被重置后配对文件会失效，iOS 升级后有时也会。重新生成一个，或在 iOS 27 上直接在机内配对，然后到“设置 › JIT”里重新导入。"),
            Item(question: "StikDebug 打开了，但 JIT 仍然是关的",
                 answer: "单独打开 StikDebug，确认它已经有你的配对文件、且 LocalDevVPN 已连接，并把 StikDebug 更新到最新版。Husk 会自己把脚本发给 StikDebug，所以 StikDebug 里不需要为 Husk 做任何配置。"),
            Item(question: "为什么又要重新开启 JIT？",
                 answer: "JIT 只在 Husk 运行期间有效。iOS 在后台关掉 Husk，或你把它划掉之后，下次启动需要重新开启 JIT。用“在本机配对”或配对文件时，只是一下点击。"),
            Item(question: "不用 JIT 也能用 Husk 吗？",
                 answer: "你可以浏览和导入应用，但安卓什么也跑不了。每个游戏和应用都需要 JIT。"),
        ]),
        Section(title: "Husk 本体", symbol: "app.badge", items: [
            Item(question: "Husk 完全打不开",
                 answer: "• **一打开就闪退：** 签名证书多半已过期。免费 Apple 账号 last 7 days. "
                       + "用你的侧载工具重新签名或重装 Husk，应用和存档都会保留。\n"
                       + "• **“不受信任的开发者”：** 到“设置 › 通用 › VPN 与设备管理”里信任你的证书。\n"
                       + "• **提示需要开发者模式：** 到“设置 › 隐私与安全性”里打开。"),
            Item(question: "游玩时 Husk 被关掉了",
                 answer: "再次打开 Husk 时它会显示发生了什么，并给出一份可分享的报告。通常是游戏内存不够，或碰到了 Husk 还不支持的东西。请关掉其他应用；如果反复出现，就分享报告。"),
            Item(question: "怎么拿到日志来反馈问题？",
                 answer: "在资源库里打开应用页面，点 **分享报告**。要看 Husk 自身的日志，去“设置 › 关于 › **打开控制台**”；在那里打开 **开发者信息** 会显示更多细节。"),
            Item(question: "怎么更新 Husk？",
                 answer: "有新版本时 Husk 会提示。用同一个侧载工具把新 IPA 覆盖安装到旧版上即可，资源库、应用和存档都会保留。"),
        ]),
        Section(title: "应用与游戏", symbol: "gamecontroller.fill", items: [
            Item(question: "怎么添加 PS4 游戏？",
                 answer: "点 + 选一个伪造包（.pkg）、一个装着多个包的文件夹，或一个解压好的游戏文件夹（含 eboot.bin 和 sce_sys）。Husk 会把它装进“文件”里的 PS4 Games，更新包则放在它所更新的游戏旁边。零售包是与某台 PS4 绑定的，装不上。PS4 游戏需要 iOS 17.4 或更新版本。"),
            Item(question: "应用打不开",
                 answer: "打开资源库里它的页面，Husk 会说明它为什么停下：• **受保护应用：** 它会检测自己是否在真安卓手机上，或用了反外挂、DRM，Husk 不会绕过这些。• **CPU 指令集不对：** APK 只有 x86 或其他非 ARM 架构，请找 ARM（arm64-v8a 或 armeabi-v7a）版本。• **应用不完整或缺少游戏数据：** APK 需要它的拆分包或 OBB，请导入完整的 .apks、.xapk 或 .apkm。• **需要 Google：** 应用要求 Husk 提供不了的 Google 账号或 Play 服务。• **用到 Husk 还不支持的东西：** 分享报告，好让它被补上。"),
            Item(question: "屏幕一直黑着",
                 answer: "大型游戏首次启动要准备代码和数据，可能长达一分钟。如果之后仍然黑屏，关掉再打开一次，若还是没变化就分享报告。"),
            Item(question: "改包或重打包的 APK 崩溃",
                 answer: "APKVISION 这类站点的重打包常把应用代码塞进自己的库，或加上篡改检测，于是更容易出问题。请试开发者发布的原始 APK，或从 APKMirror 下载。"),
            Item(question: "能导入哪些文件？",
                 answer: ".apk, and split bundles as .apks, .xapk or .apkm. Share them to Husk, open them from Files, or tap + in the Library."),
            Item(question: "游戏运行缓慢，或手机发热",
                 answer: "关掉其他应用，让手机凉下来。游戏是原生运行的，但有些活儿真机交给硬件，这里要占用 CPU。低电量模式同样会拖慢 Husk。"),
            Item(question: "可以用手柄吗？",
                 answer: "可以。在蓝牙设置里把它连到 iPhone，支持手柄的游戏就能识别到。"),
            Item(question: "游戏运行时还能用 Husk 吗？",
                 answer: "在“设置”里打开 **以窗口方式打开应用**，应用就会开在可移动、可缩放、可最小化的窗口里。"),
            Item(question: "Google 登录不可用",
                 answer: "Husk 没有 Google Play 服务，因此“使用 Google 登录”按钮可能失败。如果应用提供邮箱或其他登录方式，请改用那些。"),
        ]),
        Section(title: "存档与存储", symbol: "externaldrive.fill", items: [
            Item(question: "我的存档在哪？",
                 answer: "每个应用的数据都保存在 Husk 内。在应用页面里，**备份存档** 可以导出，**恢复存档** 可以导回，也能迁到另一台 iPhone。"),
            Item(question: "Husk 占用存储很多",
                 answer: "导入的应用及其数据都保存在 Husk 的文件夹里。不再玩的游戏可以在它的页面上移除。完整安卓系统需要另外下载约 2 GB，只有要用安卓本身时才需要。"),
        ]),
        Section(title: "安卓", symbol: "cpu", items: [
            Item(question: "应用和安卓有什么区别？",
                 answer: "大多数应用和游戏像原生应用一样直接跑在你的 iPhone 上。完整安卓系统是另一条更慢的路，留给只能在真安卓里运行的应用。"),
            Item(question: "安卓启动很久",
                 answer: "首次启动要下载安卓镜像并冷启动，需要几分钟。之后 Husk 会恢复已保存的虚拟机，快得多。"),
        ]),
    ]
}
