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
# websiteControllerBuilder
