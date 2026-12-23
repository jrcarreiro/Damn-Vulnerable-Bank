## Runtime protections

The iOS client includes the same family of runtime checks as the Android client.

| Check | Behavior |
|---|---|
| Debugger attached | Alert only |
| Debug build | Alert only |
| Simulator | Alert only |
| Jailbreak indicators | Alert and exit |
| Local TCP probe of port 27042 | Alert and exit if the port accepts a connection |

These checks are client-side. They are part of the training surface, not a guarantee of device integrity.

Dashboard launch repeats the jailbreak check.
