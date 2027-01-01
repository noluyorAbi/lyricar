# App Review playbook

Prepared replies for Resolution Center. Do not submit the app until the privacy URL works and the placeholders in the review notes are filled.

## 4.2 Minimum functionality

**Likely note:** The app is a thin Spotify companion or does not do enough on its own.

**Reply:**

Lyricar is a lyrics and glance companion for music the user already plays in Spotify. Reviewers can use the app without a Spotify login: launch Lyricar, tap Try the demo, and the invented song Amber on the Dashboard plays offline with original lyrics. Karaoke, Focus, and Verse, fourteen styles, the Live Activity, and widgets are all available in that demo. After Spotify sign-in, the live path follows the current track and can show optional LRCLIB lyrics.

**Fix if rejected anyway:** Keep the guest demo in the submitted build. Attach a short demo video recorded with `-LyricarDemo -LyricarDemoSong`. Do not submit a build whose Spotify client ID is missing if Review insists on the live path.

## 5.2 Intellectual property (lyrics)

**Likely note:** Provide rights or a license for the lyrics the app displays.

**Reply:**

Lyricar does not bundle commercial song lyrics. Guest mode and App Store screenshots use a song and lyrics written for this project. After Spotify sign-in, lyrics stay off until the user taps Show lyrics. The app then fetches lyrics at runtime from LRCLIB and attributes that source. Users can hide lyrics for a song or report them, which hides that song. Lyricar does not claim to own those lyrics. If App Review requires a commercial lyrics license before approval, we will not ship the live lyrics path until that license is in place.

**Fix if rejected anyway:** Leave live lyrics off by default (already the Release default). If Review still objects, ship a build whose live path never fetches LRCLIB and keep only the guest demo plus Spotify playback state. A real license from a lyrics publisher is the only complete fix. Attribution and a hide button do not create rights.

## 5.1.1 Login and guest access

**Likely note:** Provide a demo account, or the app requires login before any content.

**Reply:**

No account is required to review Lyricar. On first launch, tap Try the demo. That guest mode needs no Spotify login and no password. Spotify sign-in is optional and only needed to follow the reviewer's own playback. Disconnect Spotify or Leave demo is in the menu.

**Fix if rejected anyway:** Confirm the submitted build still shows Try the demo on the connect screen. Put the same steps in App Review notes.

## 2.1 App completeness / demo

**Likely note:** The reviewer could not sign in, or the demo did not work.

**Reply:**

Please use Try the demo on the first screen. It does not need Spotify, a client ID allow list, or a network lyrics lookup. If you choose Connect Spotify, the account must be added to the app's Spotify dashboard user list, and playback controls need Premium. The redirect URI is http://127.0.0.1:3000/spotify/callback.

**Fix if rejected anyway:** Add the reviewer's Spotify email to User Management if they used the live path. Keep Personal tier user slots free. Re-test guest demo on a clean install.

## CarPlay

**Likely note:** CarPlay lyrics, missing entitlement, or a distracting driving UI.

**Reply:**

The store build is signed without a CarPlay app entitlement. Apple's CarPlay audio guidelines say never to show song lyrics on the CarPlay screen, so the store build does not put lyric lines on CarPlay. Track information and playback controls stay available if a CarPlay scene is present. Lock Screen widgets and Live Activities can still appear on the CarPlay dashboard without a CarPlay app entitlement.

**Fix if rejected anyway:** Do not request or enable `com.apple.developer.carplay-audio` for a lyrics UI. If Review saw lyric lines on CarPlay, confirm the submitted binary is a Release build.

## 2.5.4 Background modes

**Likely note:** The app uses background audio without playing audio.

**Reply:**

The store build does not declare the audio background mode and does not play silent audio. Debug personal builds still can, for development only.

**Fix if rejected anyway:** Confirm the uploaded IPA was archived from Release and that `Info-Release.plist` has no `UIBackgroundModes`.

## Spotify Developer Policy (if Review or Spotify raises it)

**Likely note:** The app mixes Spotify content with lyrics from another service.

**Reply:**

On a live Spotify session, lyrics stay off until the user opts in. The lyrics canvas then shows LRCLIB lyrics without Spotify artwork or the track title. Spotify metadata, artwork, and Open Spotify are on a separate Track sheet. Guest demo uses no Spotify content.

**Fix if rejected anyway:** This reduces mixing. It does not override Spotify Policy III.5. If Spotify refuses the use case, do not launch the live lyrics path publicly.
