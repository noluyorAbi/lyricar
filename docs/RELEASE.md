# Release checklist

From paid Apple Developer Program approval to App Store submission. Nothing in this repository uploads a build unless you run `scripts/release.sh --upload`.

Bundle ID: `dev.adatepe.lyricar`
Widget bundle ID: `dev.adatepe.lyricar.widgets`
App Group: `group.dev.adatepe.lyricar`

## 0. Still blocked until Apple approves enrollment

- Paid membership
- App Store Connect access
- App ID, App Group, and distribution certificate
- CarPlay entitlement request (optional, likely to be refused; see below)

## 1. After the enrollment email

1. Open Xcode, Settings, Accounts, refresh the Apple ID.
2. Confirm the team is no longer a free Personal Team.
3. Write local config (gitignored):

```sh
./scripts/setup.sh --prefix dev.adatepe --client-id "$SPOTIFY_CLIENT_ID"
./scripts/switch-to-paid-team.sh --dry-run
./scripts/switch-to-paid-team.sh
```

`switch-to-paid-team.sh` writes `DEVELOPMENT_TEAM` into `Config/Local.xcconfig` and tries a signed Debug device build. Do not pass `--carplay` unless Apple granted `com.apple.developer.carplay-audio`.

4. In the Apple Developer portal, register:
   - App ID `dev.adatepe.lyricar` with App Groups and Live Activities
   - App ID `dev.adatepe.lyricar.widgets` with App Groups
   - App Group `group.dev.adatepe.lyricar`

Xcode automatic signing can create these if the team allows it.

## 2. Spotify before a public release

Personal / Development Mode apps are limited to 5 users. A public App Store listing needs Spotify Business tier (KYB). Until then, TestFlight is only realistic for accounts added by hand on the Spotify dashboard.

Redirect URI: `http://127.0.0.1:3000/spotify/callback`

Put the client ID in `Config/Local.xcconfig`. Never commit it.

## 3. Host the privacy policy

Publish `landing/privacy.html` at `https://lyricar.adatepe.dev/privacy` (or another stable HTTPS URL). Replace `PLACEHOLDER_SUPPORT_EMAIL` in `docs/privacy.md` and `landing/privacy.html`. App Store Connect requires a working privacy policy URL.

## 4. Unsigned verification (already done on the agent VM)

```sh
cp Config/Local.xcconfig.example Config/Local.xcconfig
xcodegen generate
cd Packages/LyricsKit && swift test && cd ../..
xcodebuild -project Lyricar.xcodeproj -scheme Lyricar \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
  -configuration Release CODE_SIGNING_ALLOWED=NO build
xcodebuild -project Lyricar.xcodeproj -scheme Lyricar \
  -destination 'generic/platform=iOS' \
  -configuration Release CODE_SIGNING_ALLOWED=NO build
```

## 5. Archive and export (signed, after enrollment)

```sh
./scripts/release.sh --dry-run
./scripts/release.sh --archive
```

`--archive` needs the paid team, a real bundle prefix, and a Spotify client ID. It writes `build/Lyricar.xcarchive` and an IPA under `build/export`.

Export uses `Config/ExportOptions.plist` with method `app-store-connect`.

## 6. Upload (only when you mean to)

Create an App Store Connect API key. Export these in the shell, never commit the `.p8`:

```sh
export APP_STORE_CONNECT_API_KEY_ID=...
export APP_STORE_CONNECT_ISSUER_ID=...
export APP_STORE_CONNECT_API_KEY_PATH=/path/to/AuthKey_XXXXXX.p8
./scripts/release.sh --upload
```

The default `scripts/release.sh` with no flags is a dry run and does not upload.

## 7. App Store Connect

1. Create the app with bundle ID `dev.adatepe.lyricar`, SKU `lyricar`, primary language English.
2. Paste metadata from `fastlane/metadata/en-US` and `fastlane/metadata/de-DE`.
3. Category: Music, secondary Entertainment (`docs/appstore/category.txt`).
4. Age rating: follow `docs/appstore/age-rating.txt`.
5. Privacy: Data Not Collected, tracking No (`docs/appstore/privacy-labels.txt`). Privacy URL as hosted.
6. Pricing: decide Free or Paid. Spotify Non-Streaming SDA rules still apply.
7. Upload screenshots from `docs/appstore/screenshots/`. Required slot: iPhone with Dynamic Island (medium display), 1206 x 2622. Also upload the large Dynamic Island set (1320 x 2868). The 6.5 inch Face ID large set is required only if the large Dynamic Island set is missing.
8. App Review notes: `fastlane/metadata/review_information/notes.txt`. Guest mode is the demo. No password.
9. Export compliance: the binary sets `ITSAppUsesNonExemptEncryption` to false. HTTPS and PKCE SHA-256 are exempt.
10. Copyright: `2026 Alperen Adatepe`.
11. Select the processed build, submit for review.

## 8. CarPlay

Read `docs/appstore/carplay-request.txt` before requesting an entitlement. Apple's CarPlay audio guidelines forbid song lyrics on the CarPlay screen. The store build signs without the CarPlay entitlement by default.

## 9. Known review risks

- Spotify Developer Policy III.5 restricts integrating song lyrics from another service with Spotify content. Guest mode avoids Spotify content. Live lyrics now require an opt-in, and the lyrics canvas is separated from the Track sheet. That reduces mixing. It does not rewrite III.5.
- Lyrics copyright: LRCLIB is community data. Apple guideline 5.2 can require proof of rights. Guest demo and screenshots use original lyrics only. Live lyrics stay off until the user opts in, and can be hidden or reported.
- Silent-audio keep-alive is disabled in Release. Lock Screen lyrics can pause after iOS suspends the app.
- Guideline 4.2: guest demo plus Live Activities and widgets are the minimum-functionality case. Keep the demo working in the submitted build.
- Guideline 5.1: privacy policy URL must work on the day of review.

## 10. Version numbers

`MARKETING_VERSION` is `1.0.0`. `CURRENT_PROJECT_VERSION` is `1`. Bump the build number for every upload:

```sh
LYRICAR_BUILD_NUMBER=2 ./scripts/release.sh --archive
```
