# Storage

Session values use `SharedPreferencesAsync` so the iOS keys stay unprefixed.

| Key | Type | Written by | Notes |
|---|---|---|---|
| `apiurl` | String | Health Check | Default read is null |
| `accesstoken` | String | Login success | Logout and password reset leave the token in place |
| `isloggedin` | bool | Login true; logout and password reset false | Default false. Home session restore trusts this flag and does not validate the token |

The client does not persist `flutter.apiurl`, `flutter.accesstoken`, or `flutter.isloggedin`.

The preference store is backup-eligible, matching Android `allowBackup=true`.

Hardcoded values that are not stored:

- XOR secret `amazing`
- Health Check blob `GmdBWksdEwAZFAlLVEdDX1FKS0JtQU1DHggaBkNXQQFjTkdBTUMJBgMCFQUIFA5MXUFPDxUdBg4PCkNWY05HQU1DFAYaDwgDBlhTTkUSAgwfHQcJBk9rWkkTbRw=`
- Frida probe `127.0.0.1:27042`
- Default web URL `https://www.xe.com/`

In-memory route arguments:

- Transfer picker passes `Account Number\n<account>\n\n`. Send Money posts the retyped field.
- Pending list passes `ID\t\t:<id>`. Approve posts the retyped field.
