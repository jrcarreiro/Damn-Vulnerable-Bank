# Weaknesses

This page names client weaknesses and their impacts. It does not include attack procedures.

| Weakness | Impact |
|---|---|
| Hardcoded XOR secret `amazing` | Request and response bodies can be recovered by anyone who knows the client algorithm |
| Plaintext preference keys | `apiurl`, `accesstoken`, and `isloggedin` remain readable in the app store |
| Session restore trusts `isloggedin` | A stored flag opens Dashboard without checking token expiry |
| Logout and password reset leave `accesstoken` | The previous token stays on the device after the session flag is cleared |
| Cleartext HTTP and arbitrary ATS loads | Lab traffic and web-view content can travel without TLS |
| Token and payload logging | Access tokens and decrypted JSON can appear in device logs |
| Backup-eligible preferences | Session values can leave the device through a backup |
| Ungated `dvbflutter://balance` and `dvbflutter://transfer` | Balance and transfer screens open without a login check |
| Currency Rates extras-present `url` load | A crafted extras-present launch can point the web view at an arbitrary URL |
| Currency Rates missing-data crash | An extras-present launch with no data URI fails the screen |
| Transfer biometric gate is client-side | The transfer request is sent only after a local prompt, and the success toast appears before the API returns |
| Approve tile shown to every user | Pending-beneficiary approval is reachable without a client admin check |
| Profile admin label always `No` | The profile screen does not reflect the server admin flag |
| Transfer picker lists unapproved rows | Unapproved beneficiaries can be chosen for transfer |
| Register, add, approve, and change-password ignore `status.code` | HTTP success is treated as success even when the decrypted status is not 200 |
| No certificate pinning | The client accepts the presented TLS identity for HTTPS URLs |

Runtime checks toast or leave a screen. They are easy to observe and are not a strong control.
