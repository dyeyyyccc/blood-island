#!/bin/sh
# Exercise the actual embedded provider view with throwaway stand-ins for the CLIs.
set -eu
cd "$(dirname "$0")"
swift build -c release --disable-automatic-resolution
d=.build/release
swiftc Sources/Setup/Config.swift Tests/SetupTests/ConfigTests.swift -o .build/check
.build/check
swiftc -I "$d/Modules" "$d"/SwiftTerm.build/*.o Sources/Setup/Provider.swift Sources/Setup/Config.swift Tests/ProviderTests/ProviderTests.swift -o .build/check-providers
.build/check-providers
