# Publishing Doodh Hisaab on Google Play

Everything needed is in this folder, except the files marked **you**.

## Files

| What | Where |
| --- | --- |
| App bundle to upload | `release/doodh-hisaab-1.0.0.aab` |
| APK for installing directly on a phone | `release/doodh-hisaab-1.0.0.apk` |
| App icon 512 × 512 | `graphics/icon_512.png` |
| Feature graphic 1024 × 500 | `graphics/feature_graphic_1024x500.png` |
| Phone screenshots | `screenshots/` (upload 01–05; `01_home_dark.png` is optional) |
| Listing text (English + Hindi) and release notes | `store_listing.md` |
| Privacy policy | `privacy_policy.html` (**you** must host it and put in your email) |
| Upload key | `C:\Users\91739\Documents\milk\release-key\` (**back it up now**) |

## Steps

1. **Developer account.** Sign up at play.google.com/console (one-time US$25).
   New personal accounts must run a closed test with at least 12 testers for
   14 days before the first production release.
2. **Host the privacy policy.** Replace `YOUR_SUPPORT_EMAIL` in
   `privacy_policy.html`, then put it online, for example with GitHub Pages
   or Google Sites, and copy the link.
3. **Create the app.** Name `Doodh Hisaab - Milk Ledger`, default language
   English (India) or Hindi, App, Free.
4. **App content** (Policy → App content):
   - Privacy policy: paste the link.
   - Ads: **No ads**.
   - App access: **All functionality is available without special access**.
   - Content rating: fill the questionnaire; category **Utility**,
     answer *No* to every content question.
   - Target audience: **18 and over**.
   - News app: No. Government app: No. Financial features: choose
     **"My app doesn't provide any financial features"**. The app only
     records payments and hands UPI payments to the person's own UPI app;
     it does not move money itself.
   - Health: none.
   - Data safety: see below.
5. **Store listing.** Copy from `store_listing.md` and upload the graphics.
6. **Release.** Testing → Closed testing (or Production when allowed) →
   Create release → let Google manage the app signing key (Play App
   Signing) → upload `app-release.aab` → paste release notes → review and
   roll out.

## Data safety answers

| Question | Answer |
| --- | --- |
| Does your app collect or share any of the required user data types? | **No** |
| Is all of the user data collected by your app encrypted in transit? | Not applicable (nothing is collected) |
| Do you provide a way for users to request that their data is deleted? | Data is stored only on the device; uninstalling deletes it |

Reason: nothing is sent to the developer or any server. Data that leaves
the phone does so only when the person shares a file or pays through
their own UPI app, which Play does not count as collection.

## If Play Console asks about permissions

- **Foreground service (short service):** added by the background-work
  library that runs **automatic backups**. It runs briefly while a backup is
  written and never in the background otherwise.
- **Notifications / boot completed:** daily milk and payment reminders.
- **Biometric:** optional App lock.

## Every future update

1. Raise the version in `pubspec.yaml`, e.g. `version: 1.0.1+2`. The number
   after `+` must go up by at least 1 every upload.
2. `flutter build appbundle --release`
3. Upload the new `.aab` as a new release.

Always sign with the same upload key in `release-key`.
