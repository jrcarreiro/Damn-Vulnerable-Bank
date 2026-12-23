## Tools

To inspect the iOS client you typically need:

* A Mac with Xcode 27 or newer
* An iOS Simulator or a physical device
* The repository backend (`BackendServer`)
* A proxy or network inspector if you want to observe HTTP traffic
* Console.app or Xcode's debug console for unified logs

The Android toolchain (`adb`, `apktool`, Genymotion) is not used for this client.

## Backend

Start the API before using the app. See `BackendServer/docs/README.md`.

Health check path: `/api/health/check`.
