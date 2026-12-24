## About Damn Vulnerable Bank

Damn Vulnerable Bank is an intentionally vulnerable Electron banking application for Mac. It keeps the same banking flows as the Android edition and is a practice target for desktop client security.

Explore the app first. The later pages of this guide describe setup, architecture, and the weakness catalog.

## Outline

- [Authors](authors.md)
- [Tools](tools.md)
- [Installation](installation/index.md)
- [Runtime protections](installation/runtime-protections.md)
- [Footprinting](footprinting/index.md)
    - [Response handling](footprinting/decrypt-response.md)
    - [Crypto design](footprinting/crypto.md)
- [Vulnerability catalog](exploits/index.md)
    - [REST API](exploits/exploit-1.md)
    - [Sensitive information](exploits/exploit-2.md)
    - [URL entry points](exploits/exploit-3.md)
    - [WebView and deep links](exploits/exploit-4.md)
- [Contribute](contribution.md)
- [Additional Resources](additional-resources.md)
