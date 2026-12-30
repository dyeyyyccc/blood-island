import Foundation

enum Agent: String, CaseIterable, Identifiable {
    case codex, claude, gemini, opencode
    var id: String { rawValue }
    var name: String {
        switch self {
        case .codex: return "Codex"
        case .claude: return "Claude Code"
        case .gemini: return "Gemini CLI"
        case .opencode: return "OpenCode"
        }
    }
    var guide: String {
        switch self {
        case .codex: return "https://developers.openai.com/codex/cli/"
        case .claude: return "https://code.claude.com/docs/en/setup"
        case .gemini: return "https://geminicli.com/docs/get-started/installation/"
        case .opencode: return "https://opencode.ai/docs/"
        }
    }
    var login: [String] {
        switch self {
        case .codex: return ["login"]
        case .claude, .opencode: return ["auth", "login"]
        case .gemini: return []
        }
    }
}

struct SetupError: LocalizedError {
    let errorDescription: String?
    init(_ text: String) { errorDescription = text }
}

struct Config {
    typealias Object = [String: Any]
    let home: URL
    let app: URL
    var env = ProcessInfo.processInfo.environment
    let fm = FileManager.default
    let label = "com.dyeyyyccc.blood-island"
    var binary: URL { app.appendingPathComponent("Contents/MacOS/island") }
    var support: URL { home.appendingPathComponent("Library/Application Support/Island") }
    var marker: URL { support.appendingPathComponent("setup-v1") }
    var mute: URL { support.appendingPathComponent("alerts.mute") }
    var plist: URL { home.appendingPathComponent("Library/LaunchAgents/\(label).plist") }
    var path: String {
        ["\(home.path)/.local/bin", "\(home.path)/.opencode/bin", "\(home.path)/.npm-global/bin",
         "\(home.path)/.bun/bin", "/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin", "/usr/sbin", "/sbin"].joined(separator: ":")
    }
    func program(_ agent: Agent) -> String? {
        path.split(separator: ":").map { "\($0)/\(agent.rawValue)" }.first(where: fm.isExecutableFile)
    }
    func installed() throws {
        guard !app.path.hasPrefix("/Volumes/"), !app.path.contains("/AppTranslocation/"),
              fm.isExecutableFile(atPath: binary.path) else {
            throw SetupError("Move Blood Island to Applications and reopen it before enabling this option.")
        }
    }
    func save(_ data: Data, to url: URL) throws {
        try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }
    func loginEnabled() throws -> Bool {
        guard fm.fileExists(atPath: plist.path) else { return false }
        let item = try PropertyListSerialization.propertyList(from: Data(contentsOf: plist), format: nil) as? Object
        guard item?["Label"] as? String == label, item?["ProgramArguments"] as? [String] == [binary.path] else {
            throw SetupError("An existing login item points to a different installation.")
        }
        return item?["RunAtLoad"] as? Bool == true
    }
    func login(_ enabled: Bool) throws {
        let current = try loginEnabled()
        if current == enabled { return }
        if !enabled { try fm.removeItem(at: plist); return }
        try installed()
        let item: Object = ["Label": label, "ProgramArguments": [binary.path], "RunAtLoad": true,
            "WorkingDirectory": binary.deletingLastPathComponent().path,
            "LimitLoadToSessionType": "Aqua", "EnvironmentVariables": ["PATH": path]]
        try save(PropertyListSerialization.data(fromPropertyList: item, format: .xml, options: 0), to: plist)
    }
    func file(_ agent: Agent) -> URL {
        let custom = env[agent == .codex ? "CODEX_HOME" : "CLAUDE_CONFIG_DIR"] ?? ""
        let root = custom.hasPrefix("/") ? URL(fileURLWithPath: custom) : home.appendingPathComponent(".\(agent.rawValue)")
        return root.appendingPathComponent(agent == .codex ? "hooks.json" : "settings.json")
    }
    func configure(_ agent: Agent, apply: Bool = false) throws -> Bool {
        guard agent == .codex || agent == .claude else { throw SetupError("Unsupported alert provider.") }
        let url = file(agent)
        let old = fm.fileExists(atPath: url.path) ? try Data(contentsOf: url) : nil
        let invalid = SetupError("Couldn’t safely update \(url.lastPathComponent). Check the existing hooks.")
        guard var root = try JSONSerialization.jsonObject(with: old ?? Data("{}".utf8)) as? Object,
              var hooks = (root["hooks"] ?? Object()) as? Object else { throw invalid }
        let legacy = home.appendingPathComponent("Applications/Blood Island/island")
        var paths = [binary.path]
        if legacy.resolvingSymlinksInPath() == binary.resolvingSymlinksInPath() { paths.append(legacy.path) }
        let suffix = " --alert \(agent.rawValue)"
        let command = "'" + binary.path.replacingOccurrences(of: "'", with: "'\\''") + "'" + suffix
        let accepted = paths.map { "\"\($0)\"" + suffix } + [command]
        var changed = false
        for event in ["Stop", "PermissionRequest", "SessionEnd"] + (agent == .claude ? ["Notification"] : []) {
            guard var groups = (hooks[event] ?? [Object]()) as? [Object] else { throw invalid }
            var found = false
            for group in groups {
                guard let entries = group["hooks"] as? [Object] else { throw invalid }
                for entry in entries {
                    if let cmd = entry["command"] as? String, accepted.contains(cmd) { found = true }
                }
            }
            if found { continue }
            var group: Object = ["hooks": [["type":"command", "command":command, "timeout":2] as Object]]
            if event == "Notification" {
                group["matcher"] = "permission_prompt|idle_prompt|elicitation_dialog|elicitation_url_dialog|agent_needs_input"
            }
            groups.append(group)
            hooks[event] = groups
            changed = true
        }
        if !apply { return !changed }
        try installed()
        if changed {
            // Settings and their backups may contain private provider configuration.
            let mask = umask(0o077)
            defer { umask(mask) }
            root["hooks"] = hooks
            let data = try JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
            if let old {
                guard (try url.resourceValues(forKeys: [.isSymbolicLinkKey])).isSymbolicLink != true,
                      try Data(contentsOf: url) == old else { throw invalid }
                try old.write(to: url.appendingPathExtension("island-\(UUID().uuidString).bak"), options: .withoutOverwriting)
            }
            try save(data, to: url)
        }
        if fm.fileExists(atPath: mute.path) { try fm.removeItem(at: mute) }
        return true
    }
}
