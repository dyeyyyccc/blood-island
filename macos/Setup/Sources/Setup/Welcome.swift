import SwiftUI
import AppKit

@main
@MainActor
final class Welcome: NSObject, NSApplicationDelegate {
    private var window: NSWindow?

    static func main() {
        let app = NSApplication.shared
        let delegate = Welcome()
        app.setActivationPolicy(.regular)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "Quit Blood Island Setup", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = appMenu
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = edit
        NSApp.mainMenu = menu

        let host = NSHostingController(rootView: SetupView().preferredColorScheme(.dark))
        host.safeAreaRegions = []
        host.sizingOptions = [.preferredContentSize, .minSize]
        let w = NSWindow(contentViewController: host)
        w.styleMask = [.titled, .closable, .miniaturizable, .fullSizeContentView]
        w.title = "Blood Island Setup"
        w.titleVisibility = .hidden
        w.titlebarAppearsTransparent = true
        w.appearance = NSAppearance(named: .darkAqua)
        w.isReleasedWhenClosed = false
        w.setContentSize(host.view.fittingSize)
        w.center()
        window = w
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        window?.makeKeyAndOrderFront(nil)
        return true
    }
}

struct SetupView: View {
    let config = Config(home: FileManager.default.homeDirectoryForCurrentUser,
        app: Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent())
    @State private var login = false
    @State private var hooks = Set<Agent>()
    @State private var muted = false
    @State private var session: Session?
    @State private var error: String?
    @State private var music = ""
    @State private var signedIn = Set<Agent>()
    @State private var programs = [Agent:String]()
    @State private var alerts = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var note = "Enabling alerts adds hooks and unmutes the island. Review the commands in Codex to allow alerts."
    let pink = Color(red: 1, green: 0.32, blue: 0.46)

    func perform(_ action: () throws -> Void) {
        do { try action() } catch { self.error = error.localizedDescription }
    }
    func refresh() {
        login = (try? config.loginEnabled()) == true
        muted = config.fm.fileExists(atPath: config.mute.path)
        hooks = Set([Agent.codex, .claude].filter { (try? config.configure($0)) == true })
        for agent in Agent.allCases {
            programs[agent] = config.program(agent)
            guard let path = programs[agent], agent == .codex || agent == .claude else { continue }
            let cfg = config
            DispatchQueue.global().async {
                let p = Process()
                p.executableURL = URL(fileURLWithPath: path)
                p.arguments = agent == .codex ? ["login","status"] : ["auth","status"]
                p.environment = cfg.env.merging(["PATH":cfg.path]) { _, new in new }
                p.currentDirectoryURL = cfg.home
                p.standardInput = FileHandle.nullDevice
                p.standardOutput = FileHandle.nullDevice
                p.standardError = FileHandle.nullDevice
                guard (try? p.run()) != nil else { return }
                DispatchQueue.global().asyncAfter(deadline: .now()+10) { if p.isRunning { p.terminate() } }
                p.waitUntilExit()
                DispatchQueue.main.async {
                    if p.terminationStatus == 0 { signedIn.insert(agent) } else { signedIn.remove(agent) }
                }
            }
        }
    }
    func updateMusic() {
        guard let path = CommandLine.arguments.dropFirst().first,
              path.hasPrefix(config.support.path + "/run-"),
              let reply = try? String(contentsOfFile: path + "/music.txt", encoding: .utf8) else { return }
        let state = reply.components(separatedBy: "\t")[0]
        switch state {
        case "playing","paused","stopped": music = "Connected"
        case "denied": music = "Allow Music in Privacy & Security → Automation"
        default: music = ""
        }
    }
    func finish() {
        perform {
            try config.save(Data("done".utf8), to: config.marker)
            NSApp.terminate(nil)
        }
    }
    func agentRow(_ agent: Agent) -> some View {
        let icon: (String, Color) = switch agent {
        case .codex: ("command", .mint)
        case .claude: ("sun.max.fill", .orange)
        case .gemini: ("sparkles", .cyan)
        case .opencode: ("chevron.left.forwardslash.chevron.right", .purple)
        }
        let exe = programs[agent]
        let ready = hooks.contains(agent)
        let auth = signedIn.contains(agent)
        let status = alerts ? (ready ? (muted ? "Muted" : "Hooks installed") : "Off") : (auth ? "Signed in" : "Installed")
        return connection(icon.0, icon.1, agent.name, exe == nil ? "CLI not found" : status,
                          active: exe != nil && (alerts ? ready && !muted : auth)) {
            if let exe {
                if alerts {
                    if ready && !muted && agent == .claude {
                        Label("Enabled",systemImage:"checkmark").foregroundStyle(.mint).font(.callout.weight(.medium))
                    } else {
                        Button(ready && !muted ? "Review" : "Enable") {
                            perform {
                                _ = try config.configure(agent, apply:true)
                                refresh()
                                if agent == .codex {
                                    session = Session(agent:agent, executable:exe, review:true)
                                    note = "Review and trust the Blood Island hooks in Codex to receive alerts."
                                } else {
                                    note = "Restart any open Claude Code sessions to receive alerts."
                                }
                            }
                        }
                    }
                } else {
                    Button(auth ? "Sign in again" : "Sign in") { session = Session(agent:agent, executable:exe) }
                }
            } else {
                Button("Install guide ↗") { NSWorkspace.shared.open(URL(string:agent.guide)!) }
            }
        }
    }

    func connection<Control:View>(_ symbol:String, _ tint:Color, _ name:String, _ detail:String,
                                   active:Bool = false, @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing:12) {
            Image(systemName:symbol).font(.system(size:17,weight:.semibold))
                .foregroundStyle(tint).frame(width:36,height:36)
                .background(tint.opacity(0.14),in:RoundedRectangle(cornerRadius:11))
                .accessibilityHidden(true)
            VStack(alignment:.leading,spacing:3) {
                Text(name).font(.system(size:14,weight:.semibold))
                HStack(spacing:4) {
                    if active { Image(systemName:"checkmark.circle.fill").font(.system(size:11)) }
                    Text(detail).font(.system(size:12))
                }.foregroundStyle(active ? Color.mint : Color.white.opacity(0.68))
            }
            Spacer()
            control().buttonStyle(ActionStyle())
        }.frame(height:56)
    }

    var accounts: some View {
        VStack(spacing:0) {
            connection("music.note",pink,"Apple Music",
                       music.isEmpty ? "Sign in from the Account menu" : music == "Connected" ? music : "Allow Music in Automation",
                       active:music == "Connected") {
                Button(music.hasPrefix("Allow") ? "Permissions" : "Open Music") {
                    let url = music.hasPrefix("Allow") ?
                        URL(string:"x-apple.systempreferences:com.apple.preference.security?Privacy_Automation")! :
                        URL(fileURLWithPath:"/System/Applications/Music.app")
                    NSWorkspace.shared.open(url)
                }
            }
            ForEach(Agent.allCases) { agent in
                Divider().padding(.leading,48)
                agentRow(agent)
            }
        }
    }

    var preferences: some View {
        VStack(alignment:.leading,spacing:0) {
            agentRow(.codex)
            Divider().padding(.leading,48)
            agentRow(.claude)
            Text(note).font(.callout).foregroundStyle(.secondary).lineSpacing(2)
                .fixedSize(horizontal:false,vertical:true).padding(.vertical,14)
            Divider().padding(.bottom,14)
            connection("power",.mint,"Launch at login","Start when you sign in to this Mac") {
                Toggle("Launch at login",isOn: Binding(get:{login},set:{ value in
                    perform { try config.login(value); login = value }
                })).labelsHidden().toggleStyle(.switch).tint(.mint)
            }
        }
    }

    func turnPage() {
        withAnimation(reduced ? .linear(duration:0.12) : .snappy(duration:0.32)) { alerts.toggle() }
    }

    var body: some View {
        HStack(spacing:0) {
            IslandArt(alerts:alerts)
            VStack(alignment:.leading,spacing:0) {
                HStack(spacing:6) {
                    ForEach(0..<2) { i in
                        Capsule().fill(i == (alerts ? 1 : 0) ? pink : .white.opacity(0.2))
                            .frame(width:28,height:4)
                    }
                    Spacer()
                    Text(alerts ? "2 of 2" : "1 of 2").font(.callout.monospacedDigit()).foregroundStyle(.secondary)
                }.padding(.bottom,16)
                Text(alerts ? "Alerts & startup" : "Connect your accounts")
                    .font(.system(size:26,weight:.bold)).tracking(-0.6)
                Text(alerts ? "Get notified when a task finishes or needs your input." : "Choose the apps you use. You can skip any of them.")
                    .font(.system(size:13)).foregroundStyle(.white.opacity(0.72)).padding(.top,5)
                Group {
                    if alerts { preferences } else { accounts }
                }.frame(height:292,alignment:.top).padding(.top,13)
                Spacer()
                HStack {
                    Button(alerts ? "Back" : "Skip setup") { if alerts { turnPage() } else { finish() } }
                        .buttonStyle(.plain).foregroundStyle(.secondary)
                    Spacer()
                    Button { if alerts { finish() } else { turnPage() } } label: {
                        HStack(spacing:8) {
                            Text(alerts ? "Done" : "Continue")
                            Image(systemName:alerts ? "checkmark" : "arrow.right")
                        }
                    }.buttonStyle(ActionStyle(primary:true)).keyboardShortcut(.defaultAction)
                }
            }.padding(.horizontal,32).padding(.vertical,28).frame(width:434,height:500)
                .background(Color(white:0.095))
        }.frame(width:734,height:500).ignoresSafeArea()
        .onAppear {
            NSApp.activate(ignoringOtherApps:true)
            refresh()
        }
        .task { while !Task.isCancelled { updateMusic(); try? await Task.sleep(for:.seconds(2)) } }
        .onReceive(NotificationCenter.default.publisher(for:NSApplication.didBecomeActiveNotification)) { _ in if session == nil { refresh() } }
        .sheet(item:$session,onDismiss:refresh) { ProviderSheet(session:$0,config:config) }
        .alert("Setup needs attention",isPresented:Binding(get:{error != nil},set:{_ in error=nil})) { Button("OK") {} } message: { Text(error ?? "") }
    }
}

private struct ActionStyle: ButtonStyle {
    var primary = false
    @Environment(\.accessibilityReduceMotion) var reduced
    @Environment(\.colorSchemeContrast) var contrast
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size:primary ? 14 : 12,weight:.semibold))
            .foregroundStyle(primary ? Color.black : Color.white)
            .frame(minWidth:primary ? 128 : 98,minHeight:primary ? 38 : 28)
            .background(primary ? Color(red:1,green:0.39,blue:0.49) : Color(white:0.18),in:Capsule())
            .overlay(Capsule().stroke(.white.opacity(contrast == .increased ? 0.6 : 0.09)))
            .contentShape(Capsule())
            .brightness(configuration.isPressed ? -0.09 : 0)
            .scaleEffect(configuration.isPressed && !reduced ? 0.97 : 1)
            .animation(.easeOut(duration:0.12),value:configuration.isPressed)
    }
}
