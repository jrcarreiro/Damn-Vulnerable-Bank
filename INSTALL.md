## Installation and usage manual

- Clone the repository and start the backend as described in `BackendServer/docs/README.md`.

### Swift iOS client

- Open `DamnVulnerableBank-iOS/DamnVulnerableBank.xcodeproj` in Xcode 27 or newer.
- Select an iPhone simulator running iOS 18 or newer, or a connected device.
- Build and run the `DamnVulnerableBank` scheme.

### Electron Mac client

```bash
cd DamnVulnerableBank-macOS
npm install
npm start
```

### Flutter iOS client

See `DamnVulnerableBank-flutter-ios/README.md`.

### First use

- After launch, enter the backend URL on the home screen, for example `http://127.0.0.1:3000`.
- Confirm the server with Health Check.
- Create an account with Signup, or use a seeded account, then log in.
- Use the dashboard for banking operations.
- Log in as admin to approve beneficiaries.

The database is pre-populated with a few users for quick exploration.

| Username | Password | Account Number | Beneficiaries | Admin privileges |
|---|---|---|---|---|
| user1 | password1 | 111111 | 222222, 333333, 444444 | No |
| user2 | password2 | 222222 | None | No |
| user3 | password3 | 333333 | None | No |
| user4 | password4 | 444444 | None | No |
| admin | admin | 999999 | None | Yes |

## Building the Swift iOS client from the command line

```bash
cd DamnVulnerableBank-iOS
xcodegen generate
xcodebuild -scheme DamnVulnerableBank -destination 'platform=iOS Simulator,name=iPhone 17' -configuration Debug
```

Use Xcode 27.2 and the Swift 6.4 toolchain that ships with it.

## URL scheme

The Swift iOS client registers `dvbaios://`.

- `dvbaios://balance` opens the balance screen
- `dvbaios://transfer` opens the transfer screen
- `dvbaios://currency?url=` opens Currency Rates, optionally with a `url` query value

The Mac client registers `dvbamac://`.

- `dvbamac://balance` opens the balance screen
- `dvbamac://transfer` opens the transfer screen
- `dvbamac://currency?url=` opens Currency Rates, optionally with a `url` query value

The Flutter iOS client registers `dvbflutter://`. See `DamnVulnerableBank-flutter-ios/docs/deeplinks.md`.
