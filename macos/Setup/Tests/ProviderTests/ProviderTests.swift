import SwiftUI
import AppKit
import SwiftTerm

@main struct Check {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let config = Config(home:root,app:root,env:[:])
        try! FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
        defer { try? FileManager.default.removeItem(at:root) }
        let exe = root.appendingPathComponent("stub")
        try! Data("#!/bin/sh\necho \"$@\" > result\n".utf8).write(to:exe)
        try! FileManager.default.setAttributes([.posixPermissions:0o700],ofItemAtPath:exe.path)
        for (agent,args) in [(Agent.codex,"login"),(.claude,"auth login"),(.opencode,"auth login"),(.gemini,""),(.codex,"--no-alt-screen")] {
            let session = Session(agent:agent, executable:exe.path,review:args=="--no-alt-screen")
            let w = NSWindow(contentViewController:NSHostingController(rootView:ProviderView(session:session,config:config)))
            w.contentView?.layoutSubtreeIfNeeded()
            RunLoop.main.run(until:Date().addingTimeInterval(0.5))
            let result = root.appendingPathComponent("result")
            guard (try? String(contentsOf:result,encoding:.utf8)) == args+"\n" else { print("Failed",agent,args); exit(1) }
            try! FileManager.default.removeItem(at:result)
            print("Passed",agent,args)
            w.contentViewController=nil
        }
    }
}
