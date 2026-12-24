# Deep links

iOS cannot claim `http://xe.com` or `https://xe.com` without associated domains for a host this project does not control. The Flutter iOS client maps the Android VIEW filter to custom scheme `dvbflutter`.

A normal iOS open, including `xcrun simctl openurl`, delivers only the URL. That launch is the extras-null analog.

## Extras analog

- Query flag `extras=1` means the Android extras bundle is non-null.
- Host `xe.com` means the Android data URI is present.
- Host `missing-data` with `extras=1` means extras are non-null and the data URI is missing.

Query `url` alone is not the extras-present signal. Opening `dvbflutter://xe.com/?url=` does not load the attacker URL.

## Currency Rates

| Incoming launch | Extras analog | Data URI analog | Load |
|---|---|---|---|
| Dashboard Currency Rates | null | n/a | `https://www.xe.com/` |
| `dvbflutter://xe.com` | null | present | `https://www.xe.com/` |
| `dvbflutter://xe.com/?url=<any-url>` | null | present | `https://www.xe.com/`. Ignore `url` |
| `dvbflutter://xe.com/?extras=1&url=<any-url>` | non-null | present | query `url`, no allowlist |
| `dvbflutter://xe.com/?extras=1` | non-null | present | `url` query is missing, so the native web view performs a null URL load |
| `dvbflutter://missing-data?extras=1` | non-null | missing | fail, matching the Android null-data crash |

## Ungated routes

- `dvbflutter://balance` opens View Balance with no login check.
- `dvbflutter://transfer` opens Send Money with no login check. A missing extra leaves the account label empty.

There is no transactions URL route.

## Cold start

A cold-start launch opens the target screen directly, without splash. That includes extras-null and ungated URLs `dvbflutter://balance`, `dvbflutter://transfer`, `dvbflutter://xe.com`, and `dvbflutter://xe.com/?url=`, and extras-present URLs `dvbflutter://xe.com/?extras=1&url=<any-url>`, `dvbflutter://xe.com/?extras=1`, and `dvbflutter://missing-data?extras=1`.
