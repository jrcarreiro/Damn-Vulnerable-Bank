## Install Application

1. Start the backend from `BackendServer`.
2. For the hybrid Mac host, run the Electron app from `DamnVulnerableBank-hybrid/electron`.
3. For the hybrid iOS host, open `DamnVulnerableBank-hybrid/ios/DamnVulnerableBankHybrid.xcodeproj` and run it on a simulator.
4. For the original Mac client, in `DamnVulnerableBank-macOS` run `npm install` and `npm start`.
5. For the Flutter iOS client, see `DamnVulnerableBank-flutter-ios/docs/install.md`.

The iOS hybrid host is a WKWebView shell. It is not an Electron app.

The splash screen stays up for three seconds, then the home screen appears.

On the home screen:

* Enter the backend URL, for example `http://127.0.0.1:3000`
* Click Health Check
* Use Login or Signup

Seeded accounts are listed in `INSTALL.md`.
