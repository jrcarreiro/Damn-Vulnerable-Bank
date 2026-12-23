# Architecture

The Flutter iOS client has three parts:

1. Flutter UI in `lib/`, using `material_ui` screens that match the 16 Android activities.
2. A generated iOS host in `ios/`, with bundle id `com.app.damnvulnerablebank.flutter`, URL scheme `dvbflutter`, Face ID usage text, ATS arbitrary loads, and a small runtime-check channel.
3. The existing shared `BackendServer`. This client does not change the backend.

## Client layers

| Layer | Role |
|---|---|
| `lib/screens` | The 16 screens, navigation, copy, and preserved bugs |
| `lib/networking` | Health GET, encrypted POST bodies, Bearer token, encrypted response decode |
| `lib/crypto` | Repeating XOR with secret `amazing`, then Base64 |
| `lib/storage` | `SharedPreferencesAsync` keys `apiurl`, `accesstoken`, and `isloggedin` |
| `lib/deeplink` | `dvbflutter` parsing and Currency Rates extras rules |
| `lib/security` | Debugger, simulator, jailbreak, and Frida probes |
| `ios/Runner` | UIScene host, Info.plist, native runtime checks, and the Currency Rates web view that can load a null URL |

## Request envelope

Encrypted calls send JSON `{"enc_data":"<xor+base64>"}`. Encrypted responses are read from `enc_data`. Authenticated calls send `Authorization: Bearer <accesstoken>`. The base URL is the stored `apiurl` string concatenated with the path. There is no default host and no trailing-slash cleanup.

Health Check is a plain GET. Profile, balance view, beneficiary view, pending beneficiaries, and transactions view POST a null body. The server still encrypts those responses.

## Release form

Dart AOT is the release form. Flutter release obfuscation is optional and is not required to match the Android client.
