# website_controller

A Flutter app for the home feature and product/category management.

## Supabase setup

This app requires a Supabase project to be initialized before the app bootstraps.
Set the values at runtime using `dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Replace both example values with the Project URL and publishable key (or legacy
anon key) from your Supabase project's API settings. Do not use the
`service_role` or secret key in a client app. Startup stops with a
configuration error if either value is missing or still a placeholder.

## Google Analytics sign-in on macOS

Google Sign-In on macOS uses the OAuth client IDs and callback URL scheme in
`macos/Runner/Info.plist`. The app also needs the Google Sign-In keychain access
group in its entitlements. In Xcode, select the Runner target and configure
Signing & Capabilities with an Apple Development team before building; the
keychain entitlement cannot be signed with an ad-hoc identity.

## Google Analytics sign-in on Windows

The `google_sign_in` plugin does not support Windows. Windows sign-in uses the
system browser with OAuth 2.0 authorization code flow and PKCE. Create a
Desktop app OAuth client ID in Google Cloud, then pass it at build/run time:

```bash
flutter run -d windows \
  --dart-define=GOOGLE_DESKTOP_CLIENT_ID=your-desktop-client-id.apps.googleusercontent.com
```

Only the public Desktop client ID is needed; do not include or commit a client
secret. The app stores the refresh token in Windows secure storage.
# websiteControllerBuilder
