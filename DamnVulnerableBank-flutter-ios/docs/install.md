# Install and run

## Host requirements

| Tool | Version |
|---|---|
| Flutter | 3.50.4 stable, pinned in `.fvmrc` |
| Dart | 3.14.4, bundled with Flutter 3.50.4 |
| macOS | 26.6 or later |
| Xcode | 27.3 |
| iOS SDK | 27.3 |
| Deployment target | iOS 18.0 |

This client is iOS only. The generated host keeps UIScene. `FlutterDeepLinkingEnabled` is false because `app_links` owns `dvbflutter` delivery.

## Backend

Start the existing `BackendServer`. The compose file publishes port 3000. The home screen hint still shows the Android example `http://127.0.0.1:8000`. Type the real URL. On the iOS simulator that URL is typically `http://127.0.0.1:3000`.

Health Check saves the typed URL, then GETs `/api/health/check`. Later screens concatenate that stored value with each API path.

## Simulator run

```bash
cd DamnVulnerableBank-flutter-ios
flutter pub get
flutter run
```

A default simulator often has no enrolled Face ID. Send Money then follows the none-enrolled toast path. Enroll Face ID or a device passcode in the simulator before exercising a successful transfer prompt.

Cleartext HTTP is allowed through App Transport Security arbitrary loads, including web-view content.

## Deep-link checks

After the app is installed on a simulator:

```bash
xcrun simctl openurl booted 'dvbflutter://balance'
xcrun simctl openurl booted 'dvbflutter://transfer'
xcrun simctl openurl booted 'dvbflutter://xe.com'
xcrun simctl openurl booted 'dvbflutter://xe.com/?url='
xcrun simctl openurl booted 'dvbflutter://xe.com/?extras=1&url='
xcrun simctl openurl booted 'dvbflutter://xe.com/?extras=1'
xcrun simctl openurl booted 'dvbflutter://missing-data?extras=1'
```

See [Deep links](deeplinks.md) for the extras-null and extras-present mapping.
