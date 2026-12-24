<h1 align="center">Damn Vulnerable Bank</h1>

<p align="center">
  <b>Android, Swift iOS, Mac, Flutter, and hybrid clients</b>
</p>

## About application

Damn Vulnerable Bank is an intentionally vulnerable banking application. This repository contains the Swift iOS client, a hybrid client that reuses one HTML/JS banking UI, the Electron Mac client, the Flutter iOS client, the original Android client, and the shared REST backend.

Each client is a functional copy of the Android client: same screens, same API contract, and the same classes of client-side weaknesses, mapped to that platform.

- The hybrid Mac host runs the shared UI in Electron.
- The hybrid iOS host runs the same UI in a WKWebView shell. That host is not an Electron binary.

## Features

- [x] Sign up
- [x] Login
- [x] My profile interface
- [x] Change password
- [x] Home screen field to update backend URL
- [x] Biometric check before transferring funds
- [x] View balance
- [x] Transfer money via manual entry
- [x] Add beneficiary
- [x] View beneficiary
- [x] View transactions history
- [x] Admin approval of pending beneficiaries
- [x] Currency rates WebView

## List of vulnerabilities in the application

To keep things crisp and interesting, this section is hidden. Toggle it only after exploring the application.

<details>
  <summary>Spoiler Alert</summary>

- [x] Jailbreak, simulator, privilege, and virtual-machine detection
- [x] Anti-debugging checks and Frida port detection
- [ ] TLS pinning
- [x] Hardcoded sensitive information
- [x] Unified logging and console logging leakage
- [x] Insecure local storage of the session token
- [x] URL-scheme entry points that open sensitive screens
- [x] Weak request/response obfuscation
- [x] WebView with JavaScript enabled
- [x] Deep links that load an attacker-controlled URL
- [x] Cleartext HTTP allowed
- [x] Client-side only biometric gate

</details>

## Project layout

- `DamnVulnerableBank-iOS/` — iOS app (Swift 6, Xcode 27)
- `DamnVulnerableBank-hybrid/` — shared renderer, Electron Mac host, iOS WKWebView host
- `DamnVulnerableBank-macOS/` — Electron Mac app
- `DamnVulnerableBank-flutter-ios/` — Flutter iOS app
- `DamnVulnerableBank/` — original Android app
- `BackendServer/` — Node.js + MySQL API used by the clients
- `guide/` — MkDocs guide for the Swift iOS, hybrid, and Mac clients

## Core Team

Damn Vulnerable Bank was created by Rewanth Tammana (REST API), Akshansh Jaiswal (Android App), and Hrushikesh Kakade (Android App).

See `guide/authors.md`.
