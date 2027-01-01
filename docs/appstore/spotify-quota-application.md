# Spotify Business tier application (Lyricar)

Ready-to-paste answers for the Spotify Developer Dashboard. As of 1 January 2027, Extended Quota Access is the **Business** tier. Personal tier apps can serve the owner plus up to 5 users. A public App Store listing needs Business.

Checked against:

- https://developer.spotify.com/business
- https://developer.spotify.com/documentation/web-api/concepts/access-tiers
- https://developer.spotify.com/blog/2026-12-08-updates-to-spotify-for-developers
- https://developer.spotify.com/policy (effective 7 January 2027 for existing developers)

## Before you apply

Spotify currently requires:

1. A **registered business** or organization with a public product.
2. **Know Your Business (KYB)** verification. Typical documents: business registration certificate, articles of incorporation, or business license.
3. An integration that complies with the Developer Terms and Developer Policy.

Spotify staff said on 22 December 2026 that they are still reviewing whether **sole traders** can apply. An individual Apple Developer account is not, by itself, a registered business.

If Alperen Adatepe does not yet have a registered company, stop here. Form or document the business first. Do not submit a Business application with invented company details.

Pending Extended Quota applications must be **reapplied** as Business tier.

The client ID stays the same after approval.

## Dashboard fields

**App name:** Lyricar

**Website:** https://lyricar.adatepe.dev

**Redirect URI:** http://127.0.0.1:3000/spotify/callback

**Bundle ID:** dev.adatepe.lyricar

**Commercial use:** The iOS app may be offered on the App Store as a Non-Streaming SDA. It does not stream Spotify audio. Playback stays in the Spotify app. Lyricar reads playback state and can send play, pause, skip, and seek.

**Who can apply:** PLACEHOLDER_LEGAL_ENTITY_NAME, a registered business. Replace with the exact legal name used in KYB.

**Company website:** PLACEHOLDER_COMPANY_WEBSITE

**Contact:** PLACEHOLDER_SUPPORT_EMAIL

## What are you building?

Lyricar is an iPhone companion for people who already play music in Spotify. After the user signs in with Authorization Code and PKCE, Lyricar reads the current track and playback position from the Spotify Web API and can send playback commands. It does not play Spotify audio.

The user can optionally turn on lyrics. Lyrics are looked up at runtime from LRCLIB, a separate lyrics database. They are not provided by Spotify. On a live Spotify session the lyrics canvas does not show Spotify artwork or the track title. Track metadata, artwork, and a link back to Spotify live on a separate Track sheet. Users can hide or report lyrics.

A guest demo plays an invented song with original lyrics and does not call Spotify.

## How will people use it?

A listener starts a song in Spotify, opens Lyricar, and sees the current playback state. If they opt in, Lyricar shows line-synced lyrics on the phone, Lock Screen, widgets, and Live Activities. The app is for personal, non-commercial listening. It is not a radio, venue, or multi-listener product.

## Which permissions does it need?

- `user-read-currently-playing`
- `user-read-playback-state`
- `user-modify-playback-state`

No playlist, library, follow, or streaming scopes.

## Why Business tier?

Personal tier is limited to the owner and up to five allow-listed users. An App Store or public TestFlight audience cannot use the app on Personal tier. Business tier is required so any Spotify user can sign in.

## Request volume

While the phone or CarPlay is showing the app, Lyricar polls currently-playing about once per second. In the background it polls about every 3 seconds and honors `Retry-After`. Lyrics lookups go to LRCLIB, not Spotify, and only after the user opts in.

## Policy notes Spotify may ask about

- **III.5 lyrics:** The product is a lyrics companion. The live path still uses Spotify playback state to time third-party lyrics. The UI now separates Spotify metadata from the lyrics canvas, requires an opt-in, and attributes both sources. This reduces mixing. It does not rewrite III.5. If Spotify requires written permission for this use case, wait for that permission before a public launch.
- **III.11 core experience:** Lyricar does not replace Spotify playback. It adds Lock Screen, widget, and optional lyrics surfaces around the existing Spotify session.
- **Attribution:** Track sheet shows Spotify metadata, artwork, and Open Spotify. Official Spotify logo assets from the Design Guidelines still need to be added before a public listing if the current text attribution is not enough.
- **No streaming:** Lyricar is a Non-Streaming SDA.

## After approval

1. Confirm the dashboard shows Business tier.
2. Keep the same client ID in `Config/Local.xcconfig`.
3. Only then submit a public App Store build that depends on Spotify sign-in for more than the allow list.
