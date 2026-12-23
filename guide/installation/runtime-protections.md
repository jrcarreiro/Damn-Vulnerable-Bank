## Runtime protections

Both hybrid hosts keep the same family of runtime checks as the Android client.

| Check | Behavior |
|---|---|
| Debugger / debug build | Alert only |
| Simulator or VM | Alert only |
| Privilege indicators | Alert and exit |
| Local TCP probe of port 27042 | Alert and exit if the port accepts a connection |
