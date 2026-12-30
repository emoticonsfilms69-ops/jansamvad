# JAN-SAMVAD Flutter app

The mobile app currently supports volunteer sign-in, viewing a volunteer's
cases, and registering a case through the Supabase `submit_case` function.
Case records deliberately do not include Aadhaar, bank-account, PIN, or OTP
fields.

## Requirements

- Flutter 3.35 or later (Dart 3.9 or later)
- A Supabase project

## Configure and run

Use the Supabase project URL (not its dashboard URL) and the project's
publishable key. For the project dashboard URL
`https://supabase.com/dashboard/project/<project-ref>`, the API URL is
`https://<project-ref>.supabase.co`.

From `mobile_app/`, copy the example below to `local.dev.json`, replacing the
placeholder values with your project URL and publishable key. This file is
git-ignored:

```json
{
  "SUPABASE_URL": "https://<project-ref>.supabase.co",
  "SUPABASE_ANON_KEY": "<publishable-key>"
}
```

If you do not already have platform runner folders, create the Android and iOS
runner projects from `mobile_app/`:

```sh
flutter create --platforms=android,ios .
```

Then run from `mobile_app/`:

```sh
flutter pub get
flutter run --dart-define-from-file=local.dev.json
```

The publishable key is intended for client apps and is not a service-role key.
Do not put the Supabase service-role key in the Flutter app or repository.

## Configure Supabase

1. Apply `supabase/migrations/20261230143000_initial_mobile_schema.sql` in the
   Supabase SQL Editor.
2. Deploy the `volunteer-login` Edge Function with
   `supabase functions deploy volunteer-login --no-verify-jwt`.
3. Configure `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and
   `SUPABASE_SERVICE_ROLE_KEY` as Edge Function secrets. The service-role key
   must remain server-side.
4. Create each volunteer in Supabase Auth with a unique email and a 6-digit
   password/PIN. Then add a matching `volunteer_profiles` row using that Auth
   user's UUID, their `E2027-####` volunteer ID, display name, district, and
   ward. Never store the PIN in `volunteer_profiles`.

The Edge Function resolves a volunteer ID to its Auth user and checks the PIN
through Supabase Auth. RLS restricts case reads to the authenticated volunteer;
case creation is available only through the security-definer `submit_case`
function.

## Download a test APK

After pushing the app code, open **Actions → Build Flutter APK → Run workflow**.
Enter the Supabase API URL and publishable key. Download the
`jansamvad-android-apk` artifact from the completed run. The workflow builds
the ARM64 APK for smaller downloads. This APK is for testing; configure Android
release signing before distributing it.
