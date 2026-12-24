# Flutter iOS client

This folder documents the Flutter iOS Damn Vulnerable Bank client only.

The app recreates the Android client's implemented screens, API calls, stored values, deep-link behavior, and preserved client bugs. It uses Flutter 3.50.4, Dart 3.14.4, `material_ui`, and a generated iOS host with UIScene.

The client is intentionally weak. It stores session values in plaintext preferences, talks HTTP, logs tokens, and exposes ungated balance and transfer routes. Those behaviors exist so the same study cases can be exercised on iOS.

Read next:

- [Install and run](install.md)
- [Architecture](architecture.md)
- [Features](features.md)
- [Storage](storage.md)
- [Deep links](deeplinks.md)
- [Runtime checks](runtime-checks.md)
- [Weaknesses](weaknesses.md)
