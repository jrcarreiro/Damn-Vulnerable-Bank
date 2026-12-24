## Response handling

Authenticated and login/register calls send JSON of the form:

```json
{ "enc_data": "<base64>" }
```

The server replies with the same envelope. The client unwraps `enc_data`, then reads:

```json
{
  "status": { "code": 200, "message": "Success" },
  "data": { }
}
```

Health Check is a plain GET to `/api/health/check`. The home screen treats HTTP success as "Api is Up".

The client also unwraps a hardcoded `enc_data` sample during Health Check and writes the result to the log or console.
