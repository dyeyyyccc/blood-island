import AppKit
import SwiftUI
import SwiftTerm

struct Session: Identifiable {
    let id = UUID()
    let agent: Agent
    let executable: String
    var review = false
    let view = LocalProcessTerminalView(frame: CGRect(x: 0, y: 0, width: 740, height: 400))
}

struct ProviderView: NSViewRepresentable {
    let session: Session
    let config: Config

    func makeNSView(context: Context) -> LocalProcessTerminalView {
        let view = session.view
        var env = config.env
        env["TERM"] = "xterm-256color"
        env["PATH"] = config.path
        env["HOME"] = config.home.path
        let args = session.review ? ["--no-alt-screen"] : session.agent.login
        view.startProcess(executable: session.executable, args: args,
            environment: env.map { "\($0.key)=\($0.value)" }, currentDirectory: config.home.path)
        DispatchQueue.main.async { view.window?.makeFirstResponder(view) }
        return view
    }
    func updateNSView(_ view: LocalProcessTerminalView, context: Context) {}
    static func dismantleNSView(_ view: LocalProcessTerminalView, coordinator: ()) { view.terminate() }
}

struct ProviderSheet: View {
    let session: Session
    let config: Config
    @Environment(\.dismiss) var dismiss
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(session.review ? "Review Codex alerts" : "Sign in with \(session.agent.name)").font(.title2.bold())
            Text(session.review ? "When Codex is ready, open Hooks and review the Blood Island commands before trusting them." :
                 "Follow the provider’s prompts here or in your browser. Close this panel when you’re done.")
            ProviderView(session: session, config: config).frame(width: 740, height: 400).clipShape(RoundedRectangle(cornerRadius: 10))
            HStack {
                if session.review || session.agent == .gemini {
                    Button(session.review ? "Open Hooks" : "Choose account") {
                        session.view.send(txt: session.review ? "/hooks\r" : "/auth\r")
                    }
                }
                Spacer()
                Button("Close") { dismiss() }
            }
        }.padding(20)
    }
}
