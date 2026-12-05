// SPDX-License-Identifier: GPL-2.0-or-later
import Darwin
import SwiftUI
import UniformTypeIdentifiers
import os

/// Settings, as the iOS Settings app lays them out: a card for the app up top, then groups of rows that each
/// push a page of their own. What belongs to the app, what belongs to the emulator, and what the thing is.
struct SettingsTab: View {
    @AppStorage(AppWindows.defaultKey) private var multitask = false
    @AppStorage(CompatibilityStore.askKey) private var askCompat = true
    @ObservedObject private var account = Account.shared

    var body: some View {
        NavigationStack {
            HuskPageList {
                Section {
                    Button { Router.shared.showProfile = true } label: { accountCard }
                        .foregroundStyle(.primary)
                } footer: {
                    if !account.signedIn {
                        Text("Husk 账号用来保存你的个人资料、游玩时长和成就，本机与 itslevii.dev 上都同步。")
                    }
                }

                Section("JIT") {
                    row(JITSettings(), "bolt.fill", .yellow, "JIT 与侧载", "内置 StikJIT，推荐方式")
                    row(JITLessSettings(), "bolt.slash.fill", .mint, "无 JIT 游玩", "不用调试器")
                }

                Section("通用") {
                    row(DiscoverView(), "sparkle.magnifyingglass", .mint, "发现", "在 F-Droid 和其他软件源里找应用")
                    row(LibrarySettings(), "square.grid.2x2.fill", .blue, "资源库", "你的应用与图标")
                    row(PerformanceSettings(), "speedometer", .orange, "性能", "渲染器、声音")
                    row(AppearanceSettings(), "paintbrush.fill", .pink, "外观", "浅色或深色、强调色、应用图标")
                    row(FontSettings(), "textformat", .indigo, "字体", "中文、日文与韩文显示")
                    row(FAQTab(), "questionmark.circle.fill", .teal, "帮助", "常见问题解答")
                    row(AboutSettings(), "info.circle.fill", .gray, "关于 Husk", "版本 \(Bundle.main.version) · \(Bundle.main.commit)")
                }

                Section {
                    Toggle(isOn: $multitask) {
                        Label {
                            VStack(alignment: .leading, spacing: 1) {
                                Text("以窗口方式打开应用")
                                Text("应用运行时继续用 Husk").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                        } icon: {
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(Color.purple.huskGradient)
                                .frame(width: 30, height: 30)
                                .overlay {
                                    Image(systemName: "macwindow.on.rectangle")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(.white)
                                }
                        }
                    }
                } header: {
                    Text("多任务")
                } footer: {
                    Text("应用和游戏会开在可移动、可缩放、可最小化到 Dock 的窗口里，类似 LiveContainer 的多任务。每个应用也能在自己的设置里覆盖这一项。")
                }

                Section {
                    Toggle(isOn: $askCompat) {
                        Label {
                            VStack(alignment: .leading, spacing: 1) {
                                Text("询问游戏运行情况")
                                Text("游玩之后，每个游戏每次更新记录一次").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                        } icon: {
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(Color.green.huskGradient)
                                .frame(width: 30, height: 30)
                                .overlay {
                                    Image(systemName: "list.bullet.clipboard")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(.white)
                                }
                        }
                    }
                    Link(destination: CompatibilityStore.site) {
                        Label("兼容性列表", systemImage: "safari")
                    }
                } header: {
                    Text("兼容性")
                } footer: {
                    Text("游戏页面和商店会展示每个应用在所有人那里的运行情况，数据来自 itslevii.dev。你的报告会连同机型、iOS 版本、Husk 构建号和 JIT 方式一起上传。")
                }

                Section {
                    row(AndroidSystemPage(), "apps.iphone", AndroidMark.green, "安卓", "实验性：在模拟器里跑完整安卓")
                    row(InputSettings(), "hand.tap.fill", .indigo, "输入", "屏幕、触摸、键盘")
                    row(NetworkSettings(), "globe", .green, "网络", "网络与已保存的会话")
                    row(SavedMachineSettings(), "externaldrive.fill", .teal, "已保存的虚拟机", "快照与自动保存")
                } header: {
                    Text("安卓模拟器")
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("设置")
        }
    }

    /// The top of Settings, as iOS puts the Apple Account there: the Husk account (or the way to sign in), and which Husk this is.
    private var accountCard: some View {
        HStack(spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                if account.signedIn { AccountAvatar(size: 60) } else { HuskMark(size: 60) }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(account.signedIn ? (account.user?.displayName ?? "Husk 账号") : "登录")
                    .font(.title3.weight(.semibold))
                Text(account.signedIn ? "@" + (account.user?.username ?? "") : "资料、游玩时长与成就")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Text("Husk \(Bundle.main.version) · \(Bundle.main.commit)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }

    private func row<D: View>(_ destination: D, _ icon: String, _ tint: Color,
                              _ title: String, _ subtitle: String) -> some View {
        NavigationLink { destination } label: {
            Label {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            } icon: {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(tint.huskGradient)
                    .frame(width: 30, height: 30)
                    .overlay {
                        Image(systemName: icon)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white)
                    }
            }
        }
    }
}

/// A Form, as the system draws one.
private struct HuskFormStyle: ViewModifier {
    func body(content: Content) -> some View {
        content.navigationBarTitleDisplayMode(.inline)
    }
}

extension View {
    func huskForm() -> some View { modifier(HuskFormStyle()) }
}

// MARK: - Library

struct LibrarySettings: View {
    @ObservedObject private var host = AndroidHost.shared
    @State private var working = false

    var body: some View {
        HuskForm {
            Section {
                DetailRow(label: "应用", value: "\(host.packages.count)", mono: false)
                DetailRow(label: "带图标",
                          value: "\(host.packages.filter { $0.iconPath != nil }.count)",
                          mono: false)
            } footer: {
                Text("列表会先写到磁盘，所以安卓还没启动完它就已经在屏幕上了。")
            }

            Section {
                Button {
                    working = true
                    Task { await host.refreshPackages(); working = false }
                } label: {
                    Label(working ? "正在刷新…" : "从安卓刷新",
                          systemImage: "arrow.clockwise")
                }
                .disabled(working || !host.isReady)

                Button {
                    AndroidHost.forgetIcons()
                    working = true
                    Task { await host.refreshPackages(); working = false }
                } label: {
                    Label("重新获取图标", systemImage: "photo.on.rectangle")
                }
                .disabled(working || !host.isReady)
            } footer: {
                Text("名称和图标来自安卓自己的启动器，它会缓存自己绘制的那一版。重新获取会丢掉 Husk 的副本并重新查询。")
            }
        }
        .huskForm()
        .navigationTitle("资源库")
    }
}

// MARK: - Fonts

/// The Chinese, Japanese and Korean fonts the bundle leaves out (#95: 58 MB of Android's 82 MB of fonts), downloaded on request. Apps
/// on the translation layer find them where Android keeps them, through fonts.xml, which already names the file.
@MainActor
final class CJKFonts: ObservableObject {
    static let shared = CJKFonts()
    static let fileName = "NotoSansCJK-Regular.ttc"
    static let source = URL(string: "https://github.com/notofonts/noto-cjk/raw/main/Sans/OTC/NotoSansCJK-Regular.ttc")!
    nonisolated static var directory: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Fonts", isDirectory: true)
    }
    nonisolated static var installed: Bool { FileManager.default.fileExists(atPath: directory.appendingPathComponent(fileName).path) }

    @Published private(set) var isInstalled = CJKFonts.installed
    @Published private(set) var downloading = false
    @Published private(set) var failure: String?

    func download() {
        guard !downloading else { return }
        downloading = true
        failure = nil
        Task {
            do {
                let (temp, response) = try await URLSession.shared.download(from: Self.source)
                guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
                try FileManager.default.createDirectory(at: Self.directory, withIntermediateDirectories: true)
                let dest = Self.directory.appendingPathComponent(Self.fileName)
                try? FileManager.default.removeItem(at: dest)
                try FileManager.default.moveItem(at: temp, to: dest)
                HuskLog.log("fonts", "CJK fonts installed at \(dest.path)")
                isInstalled = true
            } catch {
                failure = "下载失败：\(error.localizedDescription)"
                HuskLog.log("fonts", "CJK font download failed: \(error.localizedDescription)")
            }
            downloading = false
        }
    }

    func remove() {
        try? FileManager.default.removeItem(at: Self.directory.appendingPathComponent(Self.fileName))
        isInstalled = Self.installed
    }
}

struct FontSettings: View {
    @ObservedObject private var fonts = CJKFonts.shared

    var body: some View {
        HuskForm {
            Section {
                if fonts.isInstalled {
                    Label("已安装", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                    Button(role: .destructive) { fonts.remove() } label: { Label("移除", systemImage: "trash") }
                } else {
                    Button { fonts.download() } label: {
                        Label(fonts.downloading ? "正在下载…" : "下载（19.5 MB）", systemImage: "arrow.down.circle")
                    }
                    .disabled(fonts.downloading)
                }
                if let failure = fonts.failure { Text(failure).font(.caption).foregroundStyle(.red) }
            } header: {
                Text("中日韩文字")
            } footer: {
                Text("Noto Sans CJK，安卓为这些语言使用的字体。自己绘制文字的游戏和应用（Unity、Flutter、cocos2d-x）没有它时会把这些字显示成空白方块。下次打开应用时生效。")
            }
        }
        .huskForm()
        .navigationTitle("字体")
    }
}

// MARK: - Performance

/// Whether this install was really signed with an entitlement: signing can drop them, and iOS gives no other sign that it did.
/// nil when the system does not answer.
private func huskHasEntitlement(_ name: String) -> Bool? {
    typealias Create = @convention(c) (UnsafeRawPointer?) -> UnsafeMutableRawPointer?
    typealias Copy = @convention(c) (UnsafeMutableRawPointer, CFString, UnsafeMutableRawPointer?) -> Unmanaged<CFTypeRef>?
    let all = UnsafeMutableRawPointer(bitPattern: -2)      // RTLD_DEFAULT
    guard let c = dlsym(all, "SecTaskCreateFromSelf"), let v = dlsym(all, "SecTaskCopyValueForEntitlement"),
          let task = unsafeBitCast(c, to: Create.self)(nil) else { return nil }
    defer { Unmanaged<AnyObject>.fromOpaque(task).release() }
    guard let value = unsafeBitCast(v, to: Copy.self)(task, name as CFString, nil)?.takeRetainedValue() else { return false }
    return (value as? Bool) ?? false
}

struct PerformanceSettings: View {
    @ObservedObject private var runner = QemuRunner.shared
    @State private var gpuMode =
        UserDefaults.standard.object(forKey: "husk.gpuMode") as? Bool ?? true
    @State private var sound = UserDefaults.standard.bool(forKey: "husk.sound")
    @State private var soundDevice =
        UserDefaults.standard.object(forKey: "husk.soundDevice") as? Bool ?? true

    private func entitlementRow(_ title: String, _ name: String) -> some View {
        let on = huskHasEntitlement(name)
        return LabeledContent(title, value: on == nil ? "Unknown" : on! ? "On" : "Off")
    }

    var body: some View {
        HuskForm {
            Section {
                entitlementRow("Increased memory limit", "com.apple.developer.kernel.increased-memory-limit")
                entitlementRow("Extended address space", "com.apple.developer.kernel.extended-virtual-addressing")
                LabeledContent("当前可用内存", value: ByteCountFormatter.string(fromByteCount: Int64(os_proc_available_memory()), countStyle: .memory))
            } header: {
                Text("内存")
            } footer: {
                Text("这个安装是用什么签名的。如果某一项是关的，大型游戏可能提前退出：请用能保留这些权限的方式签名 Husk。")
            }
            Section {
                Picker("渲染器", selection: $gpuMode) {
                    Text("GPU").tag(true)
                    Text("CPU").tag(false)
                }
                .pickerStyle(.segmented)
                .onChange(of: gpuMode) { v in
                    UserDefaults.standard.set(v, forKey: "husk.gpuMode")
                    HuskLog.log("ui", v ? "已选择 GPU 渲染器" : "CPU renderer selected")
                }
            } header: {
                Text("渲染器")
            } footer: {
                Text(gpuMode
                     ? "安卓通过 Metal 直接使用真实 GPU——帧率约提升四倍。这是默认选项。"
                     : "每个像素都由模拟出来的 CPU 绘制。慢得多，只在 GPU 出问题时才值得选。")
            }

            Section {
                DetailRow(label: "帧率",
                          value: runner.fps > 0
                                 ? String(format: "%.0f fps", runner.fps) : "—")
                DetailRow(label: "安卓界面",
                          value: "\(QemuRunner.lastGuestRes.w)×\(QemuRunner.lastGuestRes.h)")
            } header: {
                Text("刚刚")
            }

            Section {
                Toggle("声音", isOn: $sound)
                    .onChange(of: sound) { v in
                        UserDefaults.standard.set(v, forKey: "husk.sound")
                        HuskLog.log("ui", v ? "sound on" : "sound off")
                    }
                if sound {
                    Toggle("挂上声卡", isOn: $soundDevice)
                        .onChange(of: soundDevice) { v in
                            UserDefaults.standard.set(v, forKey: "husk.soundDevice")
                        }
                }
            } header: {
                Text("声音")
            } footer: {
                Text("挂上声卡后，安卓无法被保存——QEMU 不会给带声卡的虚拟机做快照——所以每次启动都从冷启动开始。无论开关，切换一次都要付出一次冷启动的代价。")
            }
        }
        .huskForm()
        .navigationTitle("性能")
    }
}

// MARK: - Input

struct InputSettings: View {
    @State private var landscapeGuest =
        UserDefaults.standard.bool(forKey: "husk.landscapeGuest")
    @State private var customRes = UserDefaults.standard.bool(forKey: "husk.customRes")
    @State private var widthText = InputSettings.stored("husk.resWidth", 720)
    @State private var heightText = InputSettings.stored("husk.resHeight", 1280)

    /// Sizes worth offering without typing. Deliberately short: these are the
    /// shapes a phone guest is actually run at, not a catalogue of every panel
    /// ever made.
    private static let presets: [(name: String, w: Int, h: Int)] = [
        ("Small — 360 × 800", 360, 800),
        ("HD — 720 × 1280", 720, 1280),
        ("Full HD — 1080 × 1920", 1080, 1920),
        ("Landscape HD — 1280 × 720", 1280, 720),
        ("Tablet — 1280 × 800", 1280, 800),
    ]

    private static func stored(_ key: String, _ fallback: Int) -> String {
        let v = UserDefaults.standard.integer(forKey: key)
        return String(v > 0 ? v : fallback)
    }

    /// What the typed numbers actually come to, or nothing if they are not a
    /// size the guest can be given.
    private var effective: (w: Int, h: Int)? {
        QemuRunner.validResolution(w: Int(widthText) ?? 0, h: Int(heightText) ?? 0)
    }

    var body: some View {
        HuskForm {
            Section {
                Picker("屏幕", selection: $landscapeGuest) {
                    Text("竖屏").tag(false)
                    Text("横屏").tag(true)
                }
                .pickerStyle(.segmented)
                .disabled(customRes)
                .onChange(of: landscapeGuest) { v in
                    UserDefaults.standard.set(v, forKey: "husk.landscapeGuest")
                    HuskLog.log("ui", v ? "guest panel will be landscape"
                                        : "guest panel will be portrait")
                }
            } header: {
                Text("屏幕")
            } footer: {
                Text(customRes
                     ? "自定义分辨率会自己决定屏幕形状，所以开启时这一项不起作用。横屏请填一个宽尺寸。"
                     : "安卓无法在运行后改变屏幕形状，所以竖屏屏幕上的横屏游戏会被压进一条黑边，看起来很窄小。只有以横屏创建才能铺满——竖屏应用则会加黑边。需要一次冷启动。")
            }

            Section {
                Toggle("自定义分辨率", isOn: $customRes)
                    .onChange(of: customRes) { v in
                        UserDefaults.standard.set(v, forKey: "husk.customRes")
                        store()
                        HuskLog.log("ui", v ? "自定义分辨率已开启： "
                                            + "\(widthText)x\(heightText)"
                                            : "custom resolution off")
                    }

                if customRes {
                    Picker("预设", selection: Binding(
                        get: { presetIndex },
                        set: { i in
                            guard i >= 0, i < Self.presets.count else { return }
                            widthText = String(Self.presets[i].w)
                            heightText = String(Self.presets[i].h)
                            store()
                        })) {
                        ForEach(0..<Self.presets.count, id: \.self) { i in
                            Text(Self.presets[i].name).tag(i)
                        }
                        Text("自定义").tag(-1)
                    }

                    HStack {
                        Text("宽度")
                        Spacer()
                        TextField("720", text: $widthText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .font(.technical())
                            .frame(width: 90)
                            .onChange(of: widthText) { _ in store() }
                    }
                    HStack {
                        Text("高度")
                        Spacer()
                        TextField("1280", text: $heightText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .font(.technical())
                            .frame(width: 90)
                            .onChange(of: heightText) { _ in store() }
                    }

                    if let size = effective {
                        DetailRow(label: "安卓将使用",
                                  value: "\(size.w) × \(size.h)")
                    } else {
                        Text("宽和高的取值都必须在 240 到 2560 之间。")
                            .font(.caption).foregroundStyle(.orange)
                    }
                }

                DetailRow(label: "正在运行", value: running)
            } header: {
                Text("分辨率")
            } footer: {
                Text("这块面板在虚拟机启动时构建，所以改一次就要付一次冷启动；下次保存会替换掉按旧尺寸保存的虚拟机——改回去又要一次。尺寸会取八的倍数。越大越慢：每个像素都由模拟出来的手机绘制。安卓的屏幕密度不随面板变化，所以面板变大是显示更多内容，而不是把画面放大。")
            }

            Section {
                Text("触摸始终开启。键盘和旋转控件在安卓界面底部的那条胶囊里；手柄和鼠标还没有接进去。")
                    .font(.footnote).foregroundStyle(.secondary)
            } header: {
                Text("操控")
            }
        }
        .huskForm()
        .navigationTitle("输入")
    }

    /// The panel the guest actually has, which only means anything while there
    /// is a guest: the stored value is last launch's until one starts.
    private var running: String {
        guard QemuRunner.shared.isRunning else { return "not started" }
        return "\(QemuRunner.lastGuestRes.w) × \(QemuRunner.lastGuestRes.h)"
    }

    /// Which preset the typed numbers are, if any.
    private var presetIndex: Int {
        guard let size = effective else { return -1 }
        return Self.presets.firstIndex { $0.w == size.w && $0.h == size.h } ?? -1
    }

    private func store() {
        UserDefaults.standard.set(Int(widthText) ?? 0, forKey: "husk.resWidth")
        UserDefaults.standard.set(Int(heightText) ?? 0, forKey: "husk.resHeight")
    }
}

// MARK: - Network

struct NetworkSettings: View {
    @State private var keepNetwork =
        UserDefaults.standard.object(forKey: "husk.keepNetwork") as? Bool ?? true

    var body: some View {
        HuskForm {
            Section {
                Toggle("保存后保留网络", isOn: $keepNetwork)
                    .onChange(of: keepNetwork) { v in
                        UserDefaults.standard.set(v, forKey: "husk.keepNetwork")
                    }
            } footer: {
                Text(keepNetwork
                     ? "保存会关掉应用，但让安卓框架继续运行，所以恢复后网络还能用。"
                     : "保存时连框架也停掉，并清空所有 GPU 资源，更稳——但网络可能要到冷启动后才恢复。")
            }

            Section {
                Text("安卓通过 QEMU 自建网络里的虚拟以太网卡上网。你手机网络上的设备看不到安卓，安卓也看不到它们。")
                    .font(.footnote).foregroundStyle(.secondary)
            } header: {
                Text("连接方式")
            }
        }
        .huskForm()
        .navigationTitle("网络")
    }
}

// MARK: - Play without JIT

struct JITLessSettings: View {
    @AppStorage(JITLess.key) private var jitless = false
    @ObservedObject private var certificate = SigningCertificate.shared
    @State private var pickedP12: Data?
    @State private var p12Password = ""
    @State private var cacheBytes = JITLess.cacheBytes

    var body: some View {
        HuskForm {
            Section {
                Toggle("无 JIT 游玩", isOn: $jitless)
                if cacheBytes > 0 {
                    DetailRow(label: "已转换游戏", value: ByteCountFormatter.string(fromByteCount: cacheBytes, countStyle: .file), mono: false)
                    Button(role: .destructive) {
                        JITLess.clearCache(); cacheBytes = JITLess.cacheBytes
                    } label: { Label("移除已转换游戏", systemImage: "trash") }
                }
            }
            .onAppear { cacheBytes = JITLess.cacheBytes }

            Section {
                if let info = certificate.info {
                    DetailRow(label: "团队", value: info.teamID)
                    DetailRow(label: "到期", value: info.expires.formatted(date: .abbreviated, time: .shortened), mono: false)
                    if info.expires < Date() {
                        Text("证书已过期。请在商店里刷新 Husk，然后重新导入它的证书。")
                            .font(.caption).foregroundStyle(.orange)
                    }
                } else {
                    DetailRow(label: "证书", value: "未导入", mono: false)
                }
                ForEach(SigningCertificate.Store.allCases) { store in
                    Button {
                        certificate.requestFromStore(store)
                    } label: { Label("从 \(store.title) 导入", systemImage: "arrow.down.circle") }
                }
                Button {
                    HuskFilePicker.present(types: [.pkcs12, .data], multiple: false, asCopy: true, onPick: { urls in
                        guard let url = urls.first else { return }
                        let scoped = url.startAccessingSecurityScopedResource()
                        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                        guard let data = try? Data(contentsOf: url) else { certificate.lastError = "无法读取该文件。"; return }
                        p12Password = ""
                        pickedP12 = data
                    }, onFail: { certificate.lastError = $0 })
                } label: { Label("导入 .p12 文件", systemImage: "doc.badge.plus") }
                if certificate.info != nil {
                    Button(role: .destructive) { certificate.remove() } label: { Label("移除证书", systemImage: "trash") }
                }
                if let why = certificate.lastError {
                    Text(why).font(.caption).foregroundStyle(.orange)
                }
            } header: {
                Text("证书")
            }
        }
        .huskForm()
        .navigationTitle("无 JIT 游玩")
        .sheet(isPresented: Binding(get: { pickedP12 != nil }, set: { if !$0 { pickedP12 = nil } })) {
            NavigationView {
                Form {
                    Section {
                        SecureField("密码", text: $p12Password)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    } footer: {
                        Text("输入私钥密码。没有设密码就留空。")
                    }
                }
                .navigationTitle("证书密码")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("取消") { pickedP12 = nil } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("导入") {
                            if let data = pickedP12 { certificate.importP12(data, password: p12Password) }
                            pickedP12 = nil
                        }
                    }
                }
            }
        }
    }
}

// MARK: - JIT and sideloading

struct JITSettings: View {
    @ObservedObject private var runner = QemuRunner.shared
    @ObservedObject private var jit = JITCoordinator.shared
    @State private var autoStart = Onboarding.autoStart
    @AppStorage(JITCoordinator.autoEnableKey) private var autoJIT = false
    @AppStorage(JITCoordinator.trollStoreAutoKey) private var trollStoreJIT = true
    @State private var keepAttached = JITBootstrap.keepDebuggerAttached

    private var pairingLabel: String {
        switch jit.pairingSource {
        case .onDevice: return "paired on this device"
        case .imported: return "file imported"
        case nil: return "not set up"
        }
    }

    var body: some View {
        HuskForm {
            Section {
                JITCard()
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)

            Section {
                Picker("方式", selection: $jit.method) {
                    ForEach(JITMethod.allCases) { Text($0.title).tag($0) }
                }
                DetailRow(label: "StikDebug",
                          value: JITBootstrap.isStikDebugInstalled ? "已安装" : "未找到", mono: false)
                DetailRow(label: "TrollStore",
                          value: JITBootstrap.isTrollStoreInstalled ? "已安装" : "未找到", mono: false)
                DetailRow(label: "用 TrollStore 安装",
                          value: JITBootstrap.isInstalledWithTrollStore ? "是" : "否", mono: false)
                DetailRow(label: "越狱",
                          value: JITBootstrap.debuggedAtLaunch ? "已允许应用使用 JIT"
                               : JITBootstrap.isJailbroken ? "found" : "未找到", mono: false)
                DetailRow(label: "内置配对", value: pairingLabel, mono: false)
                Button {
                    jit.showSetup = true
                } label: {
                    Label("配置 JIT", systemImage: "wand.and.stars")
                }
            } header: {
                Text("其他开启 JIT 的方式")
            } footer: {
                Text(jit.method == .automatic
                     ? jit.automaticDescription + "内置 StikJIT 需要 iOS 26、LocalDevVPN 和配对文件；在 iOS 27 上 Husk 可以自己生成配对文件。"
                     : HuskBuiltInJIT.unavailableReason ?? "内置 StikJIT 需要 LocalDevVPN 和配对文件；在 iOS 27 上 Husk 可以自己生成配对文件。")
            }

            Section {
                DetailRow(label: "调试器",
                          value: JITBootstrap.isDebuggerAttached ? "已连接" : "未连接",
                          mono: false)
                DetailRow(label: "可执行内存",
                          value: JITBootstrap.isLive ? "已取得" : "未取得", mono: false)
                // The two routes, named separately. Either one is enough, and
                // when someone reports "JIT does not work" these two rows are
                // the whole diagnosis.
                DetailRow(label: "Trap 服务",
                          value: husk_ios_jit_self_route() != nil ? "不需要"
                               : JITBootstrap.prewarmed ? "有响应" : "无响应",
                          mono: false)
                if let route = husk_ios_jit_self_route() {
                    DetailRow(label: "由 Husk 制作",
                              value: String(cString: route) == "MAP_JIT" ? "MAP_JIT（动态代码签名）" : "普通内存（已调试或越狱）",
                              mono: false)
                }
                // Cached answer only: running the probe from a view body
                // could freeze the app (see JITBootstrap.mapJITWorks).
                DetailRow(label: "MAP_JIT",
                          value: JITBootstrap.deviceEnforcesTXM ? "未使用（TXM）"
                               : JITBootstrap.mapJITResult.map { $0 ? "executes" : "refused" }
                                 ?? "未测试",
                          mono: false)
                DetailRow(label: "配置后保持调试器",
                          value: JITBootstrap.detached ? "已断开" : "已连接",
                          mono: false)
                if let why = JITBootstrap.lastFailure {
                    Text(why).font(.caption).foregroundStyle(.orange)
                }
                if !JITBootstrap.ready {
                    Button {
                        jit.enable()
                    } label: {
                        Label("用 \(jit.resolvedMethod.title) 开启 JIT", systemImage: "bolt.fill")
                    }
                    .disabled(jit.busy)
                    Button {
                        _ = JITBootstrap.requestTrollStoreAttach()
                    } label: {
                        Label("用 TrollStore 开启 JIT", systemImage: "sparkles")
                    }
                }
            } header: {
                Text("JIT")
            } footer: {
                Text("Husk 需要可写又可执行的内存，在 iOS 上这要有一个附加的调试器。有两条路：能响应 trap 请求的调试器，或者 MAP_JIT 映射——内核允许任何被调试的进程使用后者。两者有一个就够；哪一个可用取决于机型和 iOS 版本，所以 Husk 会逐项实测，而不是假设。")
            }

            if JITBootstrap.isInstalledWithTrollStore {
                Section {
                    Toggle("启动时用 TrollStore 开启 JIT", isOn: $trollStoreJIT)
                } footer: {
                    Text("每次在没有 JIT 的情况下打开 Husk，它都会请 TrollStore 开启 JIT。需打开 TrollStore 的 URL Scheme 设置。")
                }
            }

            Section {
                Toggle("启动时开启 JIT", isOn: $autoJIT)
                    .disabled(!HuskBuiltInJIT.isAvailable)
            } footer: {
                Text(HuskBuiltInJIT.isAvailable
                     ? "每次在没有 JIT 的情况下打开 Husk，它都会请内置 StikJIT 开启 JIT，游戏就绪不用手点。前提是 StikJIT 已配对配置过一次。"
                     : "需要内置 StikJIT，它在 iOS 26 及更新版本上可用。")
            }

            Section {
                Toggle("启动时开启安卓", isOn: $autoStart)
                    .onChange(of: autoStart) { v in
                        UserDefaults.standard.set(v, forKey: "husk.autoStart")
                    }
            } footer: {
                Text("JIT 可用时，Husk 一打开就启动安卓。")
            }

            Section {
                Toggle("保持调试器连接", isOn: $keepAttached)
                    .onChange(of: keepAttached) { v in JITBootstrap.keepDebuggerAttached = v }
            } footer: {
                Text("默认关闭。JIT 区域一旦占住，Husk 就断开 StikDebug，因为被 iOS 挂起的调试器下次要用时会把整个应用卡死。只有要收集 StikDebug 自己的日志时才需要打开。")
            }

            Section {
                Text("从资源库的 + 按钮或“文件”标签页安装 APK。拆分安装包——一个基础 APK 加若干配置包——必须一起选中；只装基础包会因缺少原生库而失败。")
                    .font(.footnote).foregroundStyle(.secondary)
            } header: {
                Text("侧载")
            }
        }
        .huskForm()
        .navigationTitle("JIT 与侧载")
    }
}

// MARK: - Saved machine

struct SavedMachineSettings: View {
    @ObservedObject private var runner = QemuRunner.shared
    @State private var autoSave =
        UserDefaults.standard.object(forKey: "husk.autoSave") as? Bool ?? true
    @State private var useSnapshot =
        UserDefaults.standard.object(forKey: "husk.downloadSnapshot") as? Bool ?? true
    @State private var askWhichToDelete = false
    @State private var deleteResult: String?
    @State private var askRemoveAndroid = false
    @State private var removeResult: String?
    @State private var androidBytes = GuestImage.shared.androidBytes
    @AppStorage(GuestImage.askUpdatesKey) private var askUpdates = true

    var body: some View {
        HuskForm {
            Section {
                Toggle("自动保存", isOn: $autoSave)
                    .onChange(of: autoSave) { v in
                        UserDefaults.standard.set(v, forKey: "husk.autoSave")
                        HuskLog.log("ui", v ? "automatic saving on" : "automatic saving off")
                    }
                Button {
                    QemuRunner.shared.saveState(reason: "asked from settings")
                } label: {
                    Label(runner.isSavingState ? "正在保存…" : "立即保存",
                          systemImage: "externaldrive.badge.checkmark")
                }
                .disabled(runner.isSavingState)
            } footer: {
                Text("Husk 恢复已保存的虚拟机而不重新启动，几秒就能用，不必等上几分钟。写入时画面会停住。关掉这一项就完全不会自动保存——安装应用之后也不会。")
            }

            Section {
                Button(role: .destructive) { askWhichToDelete = true } label: {
                    Label("删除已保存的虚拟机", systemImage: "trash")
                }
                .disabled(!QemuRunner.shared.hasSnapshot)
                if let deleteResult {
                    Text(deleteResult).font(.caption).foregroundStyle(.secondary)
                }
            } footer: {
                Text(QemuRunner.shared.hasSnapshot
                     ? "当前已保存："
                     + ((QemuRunner.shared.snapshotDisplay ?? "sw").contains("gl")
                        ? "GPU" : "software") + "."
                     : "什么都没保存，安卓只能冷启动。")
            }

            Section {
                Toggle("下载预启动快照", isOn: $useSnapshot)
                    .onChange(of: useSnapshot) { v in
                        UserDefaults.standard.set(v, forKey: "husk.downloadSnapshot")
                    }
            } footer: {
                Text("首次下载会多出约 2 GB。这份镜像是在软件渲染器上抓取的，因此 GPU 模式用不到它——GPU 模式会冷启动一次，之后保存自己的快照。")
            }

            Section {
                Button(role: .destructive) { askRemoveAndroid = true } label: {
                    Label("移除安卓", systemImage: "trash.slash")
                }
                .disabled(runner.isRunning || androidBytes == 0)
                if let removeResult {
                    Text(removeResult).font(.caption).foregroundStyle(.secondary)
                }
            } footer: {
                Text(androidBytes > 0
                     ? "安卓系统、它的数据和已保存的虚拟机共占用 \(ByteCountFormatter.string(fromByteCount: androidBytes, countStyle: .file))。"
                     + "翻译层上的应用和游戏不需要它们。安卓下次启动时会重新下载。"
                     : "安卓尚未下载。")
            }

            Section {
                Toggle("询问安卓更新", isOn: $askUpdates)
            } footer: {
                Text("有新的安卓镜像或快照发布时，Husk 会问一次要不要下载。在安卓下载完成之前不会询问。")
            }
        }
        .huskForm()
        .navigationTitle("已保存的虚拟机")
        .confirmationDialog("用哪个已保存的虚拟机？", isPresented: $askWhichToDelete,
                            titleVisibility: .visible) {
            Button("GPU 虚拟机", role: .destructive) { forget("gl", "GPU") }
            Button("软件虚拟机", role: .destructive) { forget("sw", "software") }
            Button("取消", role: .cancel) { }
        } message: {
            Text("安卓会冷启动一次，之后保存一份新的快照。")
        }
        .confirmationDialog("移除安卓？", isPresented: $askRemoveAndroid, titleVisibility: .visible) {
            Button("移除安卓", role: .destructive) {
                let freed = GuestImage.shared.removeAll()
                androidBytes = GuestImage.shared.androidBytes
                removeResult = "Freed \(ByteCountFormatter.string(fromByteCount: freed, countStyle: .file))."
            }
            Button("取消", role: .cancel) { }
        } message: {
            Text("安卓内安装或保存的一切都会被删除。翻译层应用的数据会保留。")
        }
    }

    private func forget(_ mode: String, _ name: String) {
        if QemuRunner.shared.forgetSnapshot(mode: mode) {
            deleteResult = "已删除 \(name) 虚拟机。下次启动会冷启动。"
        } else {
            deleteResult = "没有保存 \(name) 虚拟机，所以什么都没删。"
        }
    }
}

// MARK: - Appearance

struct AppearanceSettings: View {
    @State private var appIcon = HuskAppIcon.current
    @AppStorage(Theme.Appearance.key) private var appearance = Theme.Appearance.system
    @AppStorage(Holiday.key) private var holiday = true
    @ObservedObject private var theme = AppTheme.shared
    @Environment(\.colorScheme) private var scheme
    @State private var custom: Color = AppTheme.shared.accentColor

    private let iconColumns = [GridItem(.adaptive(minimum: 92), spacing: 14)]

    var body: some View {
        HuskForm {
            Section {
                Picker("外观", selection: $appearance) {
                    ForEach(Theme.Appearance.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .onChange(of: appearance) { v in
                    HuskLog.log("ui", "appearance: \(v.rawValue)")
                }
                Toggle("节日装饰", isOn: $holiday)
            } header: {
                Text("主题")
            } footer: {
                Text("系统跟随手机：白天浅色，夜里深色。安卓自己的界面始终是深色的——那只是另一台手机的图像。节日装饰只在 12 月到次年 1 月初出现。")
            }

            Section {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 14) {
                    ForEach(AppTheme.presets) { preset in
                        Button {
                            theme.accentColor = preset.color
                            custom = preset.color
                        } label: {
                            swatch(preset.color, selected: preset.color.themeHex == theme.accentColor.themeHex)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(preset.name)
                    }
                }
                .padding(.vertical, 6)

                ColorPicker("自定义颜色", selection: $custom, supportsOpacity: false)
                    .onChange(of: custom) { theme.accentColor = $0 }
            } header: {
                Text("强调色")
            } footer: {
                Text("给全应用的按钮、开关和选中状态上色。")
            }

            Section {
                LazyVGrid(columns: iconColumns, spacing: 14) {
                    ForEach(HuskAppIcon.allCases) { icon in
                        Button {
                            appIcon = icon
                            HuskAppIcon.apply(icon)
                        } label: {
                            VStack(spacing: 8) {
                                if let art = icon.preview(dark: scheme == .dark) {
                                    Image(uiImage: art)
                                        .resizable().scaledToFit()
                                        .frame(width: 60, height: 60)
                                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .strokeBorder(appIcon == icon ? Color.accentColor : .clear, lineWidth: 3))
                                }
                                Text(icon.title)
                                    .font(.caption)
                                    .foregroundStyle(appIcon == icon ? Color.accentColor : .primary)
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 6)
            } header: {
                Text("应用图标")
            } footer: {
                Text("自动：跟随系统外观——浅色、深色与着色。其余选项固定一种外观。切换后 iOS 会自己弹一个确认框，那个提示关不掉。")
            }
        }
        .navigationTitle("外观")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func swatch(_ color: Color, selected: Bool) -> some View {
        Circle()
            .fill(color)
            .frame(width: 34, height: 34)
            .overlay(Circle().strokeBorder(Color.primary.opacity(0.9), lineWidth: selected ? 2 : 0).padding(-4))
            .overlay {
                if selected {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(color.isLight ? .black : .white)
                }
            }
            .frame(maxWidth: .infinity)
    }
}

// MARK: - About

struct AboutSettings: View {
    @ObservedObject private var runner = QemuRunner.shared
    @State private var showLogs = false
    @AppStorage(TranslationLayer.devInfoKey) private var devInfo = false

    var body: some View {
        HuskPageList {
            Section {
                VStack(spacing: 8) {
                    HuskMark(size: 84)
                    Text("Husk").font(.title2.weight(.semibold))
                    Text("版本 \(Bundle.main.version)")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .listRowBackground(Color.clear)
            }

            Section {
                LabeledContent("构建版本", value: Bundle.main.commit)
                LabeledContent("安卓镜像", value: GuestImage.imageVersion)
                LabeledContent("渲染器",
                               value: runner.displayKind == .gl ? "GPU"
                                    : runner.displayKind == .software ? "CPU"
                                    : "Not started")
            }

            Section {
                Toggle(isOn: $devInfo) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("开发者信息")
                        Text("安卓翻译层页面里的技术细节：库报告、设备检查和运行日志。")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                if devInfo {
                    NavigationLink { TLChecksView() } label: {
                        Label("设备检查", systemImage: "stethoscope")
                    }
                    NavigationLink { MassTestView() } label: {
                        Label("批量测试", systemImage: "square.stack.3d.down.forward")
                    }
                }
                Button { showLogs = true } label: {
                    Label("打开控制台", systemImage: "terminal")
                }
            } footer: {
                Text("Husk 在 iPhone 上的真实安卓系统里运行未经修改的安卓 APK。控制台会显示 Husk 的实时日志、安卓的串口输出和 QEMU 自身的输出——这里出任何问题都靠这三个文件来诊断。")
            }
        }
        .navigationTitle("关于")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showLogs) { LogView() }
    }
}

extension Bundle {
    var version: String {
        (infoDictionary?["CFBundleShortVersionString"] as? String) ?? "?"
    }
    var commit: String {
        (infoDictionary?["HuskBuildCommit"] as? String) ?? "?"
    }
}
