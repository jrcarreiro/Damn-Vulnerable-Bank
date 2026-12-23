# Damn Vulnerable Bank for Mac

Electron client that mirrors the Android Damn Vulnerable Bank app.

## Requirements

- Node.js 20 or newer
- npm
- macOS
- Backend from `../BackendServer`

## Run

```bash
cd DamnVulnerableBank-macOS
npm install
npm start
```

Enter the backend URL on the home screen, for example `http://127.0.0.1:3000`.

## URL scheme

The Mac client registers `dvbamac://`.

- `dvbamac://balance`
- `dvbamac://transfer`
- `dvbamac://currency?url=`
