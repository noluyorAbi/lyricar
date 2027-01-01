# Lyricar privacy policy

Last updated: 31 December 2026

Lyricar is an iOS app by Alperen Adatepe. It shows line-synced lyrics for the track currently playing on the user's Spotify account.

This policy describes what the app does with information. Lyricar has no backend, no analytics SDK, no advertising, and no user account of its own.

## What stays on the device

- Spotify access and refresh tokens are stored in the iOS Keychain.
- Style, lyric mode, timing nudges, and the optional guest-demo flag are stored in on-device UserDefaults, including the App Group shared with Lyricar widgets.
- A diagnostics log may be written to the app's Documents folder. It stays on the device unless the user copies it off.

## What leaves the device

When the user connects Spotify, Lyricar talks to:

1. **Spotify** (`accounts.spotify.com` and `api.spotify.com`) to sign in with Authorization Code and PKCE, read the current playback state, and send play, pause, skip, and seek commands. Spotify receives the user's Spotify credentials during sign-in. Lyricar never sees the Spotify password.
2. **LRCLIB** (`lrclib.net`) to look up lyrics, and only after the user turns lyrics on. The request contains the track name, artist, album, and duration of the song Spotify reports. LRCLIB is a third-party service with its own policy.

Guest demo mode does not contact Spotify or LRCLIB. It plays an invented song stored in the app.

## What Lyricar does not do

- No tracking, no advertising identifier, no cross-app tracking.
- No sale of personal data.
- No collection of location, contacts, photos, microphone, or camera.
- No developer-operated server that receives listening history.

## Disconnecting Spotify

In the app menu, choose Disconnect Spotify (or Leave demo). That deletes the Keychain tokens and stops further Spotify requests. Spotify's own account page can also revoke Lyricar's access.

## Children

Lyricar is not directed at children under 13.

## Contact

PLACEHOLDER_SUPPORT_EMAIL: replace with the support address before App Store submission.
Support page PLACEHOLDER: `https://lyricar.adatepe.dev` until a dedicated support URL is published.

## Changes

If this policy changes, the date at the top will change. The current text is published at `https://lyricar.adatepe.dev/privacy` once the landing site is updated.
