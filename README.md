# YardCast

<img src="docs/icon.png" width="180" align="left" alt="YardCast">

A native Mac app for Tempest weather stations, with a dense dashboard, a menu bar readout, and widgets, using local UDP from the hub and/or the Tempest API.

App created by [Andy Rostad](https://github.com/arostad).  Released under the [MIT License](https://github.com/arostad/YardCast/blob/main/LICENSE).

<br clear="all">

## Build

On macOS 26 (Tahoe) with Xcode installed:

```bash
./build.sh
```

The release bundle is written to `build/YardCast.app`. Set `SIGN_ID` to sign with a specific identity; otherwise the script ad-hoc signs the app.

Run unit tests for the shared data layer:

```bash
swift test --package-path Packages/YardCastCore
```

Or open `YardCast.xcodeproj` and use the **YardCast** scheme (⌘B / ⌘U).

Phase 1 (**v0.2.10**) adds LAN UDP discovery, Tempest cloud (Keychain token, REST + WebSocket), automatic local/cloud failover, Settings for station and units, and live current conditions in the dashboard and menu bar. Regenerate the Xcode project after pulling Swift file changes:

```bash
python3 Scripts/write-xcodeproj.py
```