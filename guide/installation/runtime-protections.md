## Runtime protections

The Mac client includes the same family of runtime checks as the Android client.

| Check | Behavior |
|---|---|
| Debugger flags | Alert only |
| Unpackaged debug run | Alert only |
| Virtual machine indicators | Alert only |
| Privilege indicators | Alert and exit |
| Local TCP probe of port 27042 | Alert and exit if the port accepts a connection |

These checks are client-side. They are part of the training surface.
