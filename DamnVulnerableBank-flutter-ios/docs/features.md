# Features

The Flutter iOS client implements the same 16 Android screens and 12 client API calls.

## Screens

1. Splash — poster, tagline `Insecure By Design`, then Home. Splash is removed from the stack.
2. Home — login, signup, API URL, Health Check, runtime checks, and session restore to Dashboard.
3. Login — encrypted username and password. Failure opens Login again.
4. Signup — encrypted register. HTTP success toasts `User created` plus the decrypted body.
5. Dashboard — uppercase title, nine tiles, logout, jailbreak check.
6. My profile — name, account number, balance, and admin label.
7. Password reset — three password fields and a button labeled `Login`.
8. View balance — wall image and `Your Balance is $<balance>`.
9. Transfer picker — beneficiary rows, including unapproved rows. The approved line is blank after bind.
10. Send money — biometric gate, then encrypted transfer.
11. Add beneficiary — trimmed account number.
12. View my beneficiaries — account and approval text. Row tap does nothing.
13. Pending beneficiaries — account, beneficiary account, and id.
14. Approve beneficiary — retyped id parsed as an integer.
15. Transactions — from account, to account, and amount prefixes.
16. Currency rates — full-screen web view with JavaScript enabled.

Copy keeps the Android spellings `Benificiary`, `Benf`, and `Debbuger`.

## API calls

| Method | Path | Auth | Body | Caller |
|---|---|---|---|---|
| GET | `/api/health/check` | no | none | Home Health Check |
| POST | `/api/user/login` | no | encrypted `username`, `password` | Login |
| POST | `/api/user/register` | no | encrypted `username`, `password` | Signup |
| POST | `/api/user/profile` | Bearer | null | My profile |
| POST | `/api/user/change-password` | Bearer | encrypted `password`, `new_password` | Password reset |
| POST | `/api/balance/view` | Bearer | null | View balance |
| POST | `/api/balance/transfer` | Bearer | encrypted `to_account`, `amount` | Send money after biometric |
| POST | `/api/beneficiary/add` | Bearer | encrypted `account_number` | Add beneficiary |
| POST | `/api/beneficiary/view` | Bearer | null | View beneficiaries and transfer picker |
| POST | `/api/beneficiary/pending` | Bearer | null | Pending beneficiaries |
| POST | `/api/beneficiary/approve` | Bearer | encrypted `id` | Approve beneficiary |
| POST | `/api/transactions/view` | Bearer | null | Transactions |

The client does not call delete-beneficiary or transaction-download routes.

## Navigation notes

Splash opens Home and removes splash. Home session restore opens Dashboard and removes Home. Successful login, register, logout, add, approve, transfer, and password reset push the next screen and leave the previous screen on the stack.

Authenticated screens read the stored token. They do not re-check `isloggedin` on open.
