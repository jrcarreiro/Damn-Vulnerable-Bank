# DamnVulnerableBank Flutter iOS

Flutter iOS client of Damn Vulnerable Bank. This app is a study client. It talks to the existing `BackendServer` with the same XOR plus Base64 envelope used by the Android client.

This tree is additive. Android, Swift iOS, Electron Mac, the hybrid client, the backend, and the existing product docs stay in their current locations.

## Identity

| Item | Value |
|---|---|
| Display name | DamnVulnerableBank |
| Bundle id | `com.app.damnvulnerablebank.flutter` |
| URL scheme | `dvbflutter` |
| Version | 1.0.0+1 |

## Documentation

- [Overview](docs/index.md)
- [Install and run](docs/install.md)
- [Architecture](docs/architecture.md)
- [Features](docs/features.md)
- [Storage](docs/storage.md)
- [Deep links](docs/deeplinks.md)
- [Runtime checks](docs/runtime-checks.md)
- [Weaknesses](docs/weaknesses.md)

## Quick start

Use Flutter 3.50.4 on macOS 26.6 or later with Xcode 27.3. Start `BackendServer`, then from this folder:

```bash
flutter pub get
flutter run
```

Type the backend URL on the home screen. The Android hint still shows `http://127.0.0.1:8000`. A local compose backend listens on port 3000, so the simulator URL is typically `http://127.0.0.1:3000`.
