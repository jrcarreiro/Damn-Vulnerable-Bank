## Crypto design

Request and response bodies are not protected with a modern cipher.

The client and server share a short repeating key and apply a repeating XOR, then Base64. The same routine runs in both directions.

The key is stored in the application as a static string. There is no TLS pinning. The Swift iOS client allows arbitrary loads through App Transport Security, and the hybrid hosts and the Electron Mac window can load HTTP, so a lab backend can use HTTP.

This design is intentional for training. It is not suitable for a production bank.
