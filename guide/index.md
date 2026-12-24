## About Damn Vulnerable Bank

This guide describes the hybrid banking client and the original Electron Mac client. Mac runs the shared HTML/JS UI in Electron. iOS runs the same UI in a WKWebView shell. The iOS host is not Electron. The Flutter iOS client is documented in `DamnVulnerableBank-flutter-ios/docs/`.

Explore the app first. Later pages cover setup, architecture, and the weakness catalog.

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
