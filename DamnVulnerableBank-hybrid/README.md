# Damn Vulnerable Bank hybrid client

This folder contains a hybrid client that reuses one HTML/JS banking UI.

- Mac runs the UI inside Electron.
- iOS runs the same UI inside WKWebView.

The iOS host is a hybrid shell. It is not an Electron binary. Electron cannot target iOS.

The existing Swift iOS app is a separate client and is not part of this folder.

## Mac

```bash
cd electron
npm install
npm start
```

## iOS

```bash
cd ios
xcodegen generate
open DamnVulnerableBankHybrid.xcodeproj
```

Run the `DamnVulnerableBankHybrid` scheme on an iOS Simulator.

## URL schemes

- Mac Electron host: `dvbamac://`
- iOS hybrid host: `dvbhybrid://`
