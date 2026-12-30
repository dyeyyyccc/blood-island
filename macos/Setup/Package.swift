// swift-tools-version: 6.2
import PackageDescription
let package = Package(name: "IslandSetup", platforms: [.macOS(.v15)],
    dependencies: [.package(url: "https://github.com/migueldeicaza/SwiftTerm.git", revision: "493ca8597516d9467b0df4bb0adc52e3427d070a")],
    targets: [.executableTarget(name: "Setup", dependencies: ["SwiftTerm"])],
    swiftLanguageModes: [.v5])
