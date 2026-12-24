## Runtime protections

The hybrid hosts and the original Mac client include the same family of runtime checks as the Android client. Flutter iOS runtime checks are documented in `DamnVulnerableBank-flutter-ios/docs/runtime-checks.md`.

### Hybrid hosts

| Check | Behavior |
|---|---|
| Debugger / debug build | Alert only |
| Simulator or VM | Alert only |
| Privilege indicators | Alert and exit |
| Local TCP probe of port 27042 | Alert and exit if the port accepts a connection |

### Mac client

| Check | Behavior |
|---|---|
| Debugger flags | Alert only |
| Unpackaged debug run | Alert only |
| Virtual machine indicators | Alert only |
| Privilege indicators | Alert and exit |
| Local TCP probe of port 27042 | Alert and exit if the port accepts a connection |

These checks are client-side. They are part of the training surface.
