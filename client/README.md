# Taskify Flutter client

See [API.md](docs/API.md) for endpoint paths, request and response examples,
authentication behavior, and local API setup.

## Native Google sign-in

The app uses `google_sign_in` to obtain a Google ID token and posts it to
`POST /api/v1/auth/google` as `{ "idToken": "..." }`. The backend verifies
the signature and audience, then returns the app's access and refresh tokens.
The Google token is never stored as an app credential.

The request is made by `AuthService.loginWithGoogleIdToken`; the login screen
starts it through `AuthProvider.loginWithGoogle`. The API call uses JSON with
`Content-Type: application/json`:

```json
{ "idToken": "<Google ID token from GoogleSignInAccount.authentication>" }
```

The service parses the API response and saves its `accessToken` and
`refreshToken` through secure storage. Do not send a Google user ID or profile
fields in place of the ID token.

## Google Cloud and app setup

1. Create Android and iOS OAuth clients in Google Cloud Console and register
   the app's package name, signing SHA-1 fingerprints, and iOS bundle ID.
2. Create a Web application OAuth client. Set its client ID as backend
   `GOOGLE_CLIENT_ID` and set the same value as `GOOGLE_SERVER_CLIENT_ID` in
   `client/.env` so the native SDK returns an ID token intended for this backend.
3. No Google client secret or redirect URI is used for ID-token verification.
   Use HTTPS for deployed API traffic.

Copy `client/.env.example` to `client/.env`, then set `API_BASE_URL` and
`GOOGLE_SERVER_CLIENT_ID`. The default API URL is intended for the Android
emulator. `.env` values are bundled into the app, so use them only for public
configuration such as an API URL and OAuth client ID; never put secrets there.
