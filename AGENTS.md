# AGENTS.md — Hinweise für AI-Agents

## Toolchain (wichtig)
- Das eigentliche Xcode (27.0) liegt auf dem externen Volume:
  `/Volumes/RAID1-SAMSUNG-SSD-1TB/ApplicationExt/Xcode.app`
- Das System-`xcode-select` zeigt auf `/Library/Developer/CommandLineTools`,
  d. h. Xcode wird ohne Vorwissen **nicht** automatisch gefunden.
- Für `swift`/`xcodebuild`/`xcrun` daher setzen:
  `DEVELOPER_DIR=/Volumes/RAID1-SAMSUNG-SSD-1TB/ApplicationExt/Xcode.app/Contents/Developer`
  (Steht bereits in `~/.zshenv`, wenn das Volume gemountet ist; andernfalls
  pro-Kommando voranstellen: `DEVELOPER_DIR=… swift test`)
- Layout-Quirk Xcode 27: `XCTest.framework` liegt nicht mehr unter
  `Developer/Library/Frameworks/`, sondern in
  `Platforms/MacOSX.platform/Developer/Library/PrivateFrameworks/`
  (`XCTestCore` + `XCTestSupport`). SwiftPM findet XCTest damit trotzdem
  ohne zusätzliche Flags.
- `Xcode.app` auf dem RAID ist die **autoritative** Entwickler-Installation.

## sun2000Menu (SwiftPM, Unterverzeichnis)
- Tests: `cd sun2000Menu && DEVELOPER_DIR=… swift test`
- Release-Bundle + Ad-hoc-Signatur: `cd sun2000Menu && ./build-app.sh`
- App-Icon neu generieren: `cd sun2000Menu && ./Tools/make-app-icon.sh`
- Root-`build/sun2000Menu.app` ist gitignored (Laufzeit-Bundle).
