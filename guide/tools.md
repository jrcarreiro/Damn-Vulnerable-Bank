## Tools

To inspect the hybrid hosts you typically need:

* A Mac with Xcode 27 or newer for the iOS hybrid host
* Node.js and npm for the Electron Mac host
* The repository backend (`BackendServer`)
* Safari Web Inspector or Electron DevTools

To inspect the original Mac client you typically need:

* A Mac
* Node.js and npm
* The repository backend (`BackendServer`)
* A proxy or network inspector if you want to observe HTTP traffic
* Electron DevTools or the terminal for console logs

To inspect the Flutter iOS client, see `DamnVulnerableBank-flutter-ios/README.md`.

## Backend

Start the API before using the app. See `BackendServer/docs/README.md`.

Health check path: `/api/health/check`.
