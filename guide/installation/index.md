## Install Application

### Get the Swift iOS application running

1. Start the backend from `BackendServer`.
2. Open `DamnVulnerableBank-iOS/DamnVulnerableBank.xcodeproj` in Xcode 27.
3. Choose an iOS Simulator destination.
4. Run the `DamnVulnerableBank` scheme.

### Get the hybrid hosts running

1. Start the backend from `BackendServer`.
2. For the hybrid Mac host, run the Electron app from `DamnVulnerableBank-hybrid/electron`.
3. For the hybrid iOS host, open `DamnVulnerableBank-hybrid/ios/DamnVulnerableBankHybrid.xcodeproj` and run it on a simulator.

The iOS hybrid host is a WKWebView shell. It is not an Electron app.

### Get the Mac application running

1. Start the backend from `BackendServer`.
2. In `DamnVulnerableBank-macOS`, run `npm install` and `npm start`.

### Get the Flutter iOS application running

See `DamnVulnerableBank-flutter-ios/docs/install.md`.

### First launch

The splash screen stays up for three seconds, then the home screen appears.

On the home screen:

* Enter the backend URL, for example `http://127.0.0.1:3000`
* Tap or click Health Check
* Use Login or Signup

Seeded accounts are listed in `INSTALL.md`.

### Simulator notes

The Swift iOS app reports simulator detection with an alert and continues, matching the Android emulator toast. Jailbreak and Frida checks should stay quiet on a stock simulator.
