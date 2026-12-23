<h1 align="center">Damn Vulnerable Bank</h1>

<p align="center">
  <b>Mac Electron edition</b>
</p>

## About application

Damn Vulnerable Bank is an intentionally vulnerable banking application. This branch contains the Electron Mac client, the original Android client, and the shared REST backend.

The Mac app is a functional copy of the Android client: same screens, same API contract, and the same classes of client-side weaknesses, mapped to Electron.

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

<details>
  <summary>Spoiler Alert</summary>

- [x] Privilege and virtual-machine detection
- [x] Anti-debugging checks and Frida port detection
- [ ] TLS pinning
- [x] Hardcoded sensitive information
- [x] Console logging leakage
- [x] Insecure local storage of the session token
- [x] URL-scheme entry points that open sensitive screens
- [x] Weak request/response obfuscation
- [x] WebView with JavaScript enabled
- [x] Deep links that load an attacker-controlled URL
- [x] Cleartext HTTP allowed
- [x] Client-side only biometric gate

</details>

## Project layout

- `DamnVulnerableBank-macOS/` — Electron Mac app
- `DamnVulnerableBank/` — original Android app
- `BackendServer/` — Node.js + MySQL API
- `guide/` — MkDocs guide for the Mac client

## Core Team

Damn Vulnerable Bank was created by Rewanth Tammana (REST API), Akshansh Jaiswal (Android App), and Hrushikesh Kakade (Android App).
