# Runtime checks

Home runs these checks on open:

| Check | iOS mapping | On hit |
|---|---|---|
| Debugger attached | Host `P_TRACED` flag | toast `Debug from vm`, continue |
| Simulator | not a physical device | toast `Emulator Detected`, continue |
| Debug build | Flutter debug mode | toast `Debbuger is Running`, continue |
| Jailbreak | known paths and a sandbox write | toast `Phone is Rooted`, leave the screen |
| Frida | TCP connect `127.0.0.1:27042` | toast `Frida is running`, log `FRIDA CHECK`, leave the screen. Else toast `Frida is NOT running` and log `FRIDA Server NOT RUNNING` |

Dashboard repeats the jailbreak check only.

Jailbreak and Frida leave the current screen. They do not kill the process. Simulator detection toasts and continues, so a normal simulator session stays usable.

Process exit is used only by the Home and Dashboard `Really Exit?` dialogs.

Health Check also decrypts a hardcoded blob and logs the JSON under `DECRYPTING:`. Login logs the raw access token as `accesstoken`. Transfer logs decrypted JSON under `Send Money`. Pending beneficiaries log decrypted JSON as `Pending Beneficiary`.

Transport has no certificate or public-key pinning. ATS arbitrary loads allow HTTP to the lab backend and in the web view.
