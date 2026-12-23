## Install Application

### Get the application running

1. Start the backend from `BackendServer`.
2. Open `DamnVulnerableBank-iOS/DamnVulnerableBank.xcodeproj` in Xcode 27.
3. Choose an iOS Simulator destination.
4. Run the `DamnVulnerableBank` scheme.

### First launch

The splash screen stays up for three seconds, then the home screen appears.

On the home screen:

* Enter the backend URL, for example `http://127.0.0.1:3000`
* Tap Health Check
* Use Login or Signup

Seeded accounts are listed in `INSTALL.md`.

### Simulator notes

The app reports simulator detection with an alert and continues, matching the Android emulator toast. Jailbreak and Frida checks should stay quiet on a stock simulator.
