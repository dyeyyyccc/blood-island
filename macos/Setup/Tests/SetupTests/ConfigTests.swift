import Foundation
// From macos/Setup run swiftc Sources/Setup/Config.swift Tests/SetupTests/ConfigTests.swift -o .build/check && .build/check
func check(_ condition: Bool, line: Int = #line) {
    if !condition { fatalError("Check failed on line \(line)") }
}
func expectError<T>(_ action: () throws -> T) {
    do { _ = try action(); fatalError("Expected a failure") } catch {}
}

@main struct ConfigTests {
    static func main() throws {
        let tests = ConfigTests()
        try tests.testLogin()
        try tests.testMerge()
        try tests.testInvalidConfig()
        print("Passed launch at login, merge and invalid configuration tests")
    }
    func fixture() throws -> Config {
        let home = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let c = Config(home: home, app: home.appendingPathComponent("A User's Island.app"), env: [:])
        try c.save(Data(), to:c.binary)
        try c.fm.setAttributes([.posixPermissions:0o755], ofItemAtPath:c.binary.path)
        return c
    }
    func testLogin() throws {
        let c = try fixture()
        defer { try? c.fm.removeItem(at:c.home) }
        check(!(try c.loginEnabled()))
        try c.login(true)
        check(try c.loginEnabled())
        try c.login(false)
        check(!(try c.loginEnabled()))
        try c.save(Data("foreign".utf8), to:c.plist)
        expectError { try c.login(true) }
        check(try String(contentsOf:c.plist,encoding:.utf8) == "foreign")
    }
    func testMerge() throws {
        let c = try fixture()
        defer { try? c.fm.removeItem(at:c.home) }
        for agent in [Agent.codex,.claude] {
            let url = c.file(agent)
            let old = Data(#"{"unrelated":true,"hooks":{"Stop":[{"hooks":[{"command":"original"}]}],"Notification":[]}}"#.utf8)
            try c.save(old,to:url)
            try c.save(Data(),to:c.mute)
            check(!(try c.configure(agent)))
            check(try c.configure(agent, apply:true))
            check(!(c.fm.fileExists(atPath:c.mute.path)))
            let first = try Data(contentsOf:url)
            check(try c.configure(agent))
            check(try c.configure(agent, apply:true))
            check(try Data(contentsOf:url) == first)
            let root = try JSONSerialization.jsonObject(with:first) as! Config.Object
            check(root["unrelated"] as? Bool == true)
            let hooks = root["hooks"] as! [String:[Config.Object]]
            check(hooks["Stop"]?.count == 2)
            check(hooks["Notification"]?.count == (agent == .claude ? 1 : 0))
            check(String(decoding:first,as:UTF8.self).contains("original"))
            let files = try c.fm.contentsOfDirectory(at:url.deletingLastPathComponent(),includingPropertiesForKeys:nil)
            let backup = files.first{$0.pathExtension=="bak"}!
            check(try Data(contentsOf:backup) == old)
        }
    }
    func testInvalidConfig() throws {
        let c = try fixture()
        defer { try? c.fm.removeItem(at:c.home) }
        let url = c.file(.claude)
        try c.save(Data("bad json".utf8),to:url)
        expectError { try c.configure(.claude,apply:true) }
        check(try String(contentsOf:url,encoding:.utf8) == "bad json")
    }
}
