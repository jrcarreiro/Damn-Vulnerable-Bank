<h1 align="center">Damn Vulnerable Bank</h1>

<p align="center">
  <b>Hybrid Mac and iOS edition</b>
</p>

## About application

Damn Vulnerable Bank is an intentionally vulnerable banking application. This branch contains a hybrid client that reuses one HTML/JS banking UI, the existing Electron Mac client, the original Android client, and the shared REST backend.

- Mac runs the shared UI in Electron.
- iOS runs the same UI in a WKWebView hybrid shell.

The iOS hybrid host is not an Electron binary. Electron cannot target iOS. The Swift iOS app remains a separate client on its own branch.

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

## Project layout

- `DamnVulnerableBank-hybrid/` — shared renderer, Electron Mac host, iOS WKWebView host
- `DamnVulnerableBank-macOS/` — original Electron Mac client
- `DamnVulnerableBank/` — original Android app
- `BackendServer/` — Node.js + MySQL API
- `guide/` — MkDocs guide

## Core Team

Damn Vulnerable Bank was created by Rewanth Tammana (REST API), Akshansh Jaiswal (Android App), and Hrushikesh Kakade (Android App).
