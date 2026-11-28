# Slide 7.0.2 — runtime Reddit OAuth configuration

This source patch keeps Slide's own embedded login flow, uses the legacy Reddit authorization host, and defaults to the supplied `dystopia://response` callback (with the original `slide` scheme retained as an additional URL type). It does **not** replace the app identity with Dystopia.

## What changed

- `Settings → General → Reddit API` edits the OAuth Client ID, redirect URI, and Reddit developer username. Values are stored in `UserDefaults` and read dynamically by Reddift; no rebuild is needed to change the Client ID.
- Slide creates its embedded authorization URL through Reddift instead of maintaining a second hard-coded OAuth URL.
- Authorization parameters and token-exchange form data are encoded with `URLComponents`.
- OAuth `state` is generated without an embedded newline, persisted while authorization is pending (so an app relaunch does not silently lose it), checked for exact equality on callback, and consumed before the asynchronous token exchange. A repeated callback cannot exchange the same code twice.
- The exact Client ID and redirect URI used to start authorization are captured for the exchange.
- Each OAuth token stores its own `client_id`. Refresh and revoke use that saved ID, not whichever ID is currently configured. Both Reddift Keychain serialization and Slide's `LocalKeystore` preserve it.
- Tokens created before this patch, which have no `client_id`, fall back to the Client ID embedded in the app's original `reddift_config.json`, not the newly edited runtime value.
- The web-view and app URL callback paths both use the configured URI scheme. The embedded Slide URL Type still registers `slide`; changing to another scheme also requires adding that scheme to the target's URL Types in Xcode and registering the exact URI with Reddit.

## Setup

1. In Reddit's developer settings, create/use an **Installed App** (public client; no client secret).
2. Register the exact redirect URI `dystopia://response` in the Reddit Installed App settings. The app registers the `dystopia` URL scheme. The original `slide` scheme remains registered for legacy links.
3. Install/build this source, open `Settings → General → Reddit API`, and enter that app's Client ID. Keep the redirect URI exactly as registered.
4. Start a fresh login. Existing accounts keep using the Client ID stored with their tokens.

## Reproducible Reddift patch

The authorization URL uses `https://old.reddit.com/api/v1/authorize` (non-compact endpoint). The login view includes **Copy link** and **Open in Safari** controls so the user can finish authentication in a browser that already has Reddit cookies. The generated state remains random and is validated on callback; the static `RedditKit` state from example URLs is deliberately not reused.

The project continues to pin the Reddift source revision in `Podfile.lock`. The `Podfile` post-install hook applies `patches/reddift-oauth.patch` to the checked-out `Pods/reddift` source after `pod install`. It skips the patch if the runtime-config marker is already present.

If CocoaPods is run manually, use the project's normal `pod install` command from the project directory. The patch requires the standard `patch` utility (available on macOS and GitHub-hosted Ubuntu runners).

## Validation status / limitations

- Changed Swift files passed Swift's syntax parser (`swiftc -frontend -parse`).
- The Reddift patch passed a dry-run against the supplied clean `reddift.zip` source.
- This environment has no Xcode/iOS SDK, so this package has **not** been Xcode-compiled, packaged as an IPA, installed on iPad Air 1, or tested against Reddit's live OAuth service. A successful login is not claimed until an Xcode build and device/CI test are completed.
- The patch is based on the original Slide 7.0.2 source archive and the supplied Reddift source. It does not silently merge the unrelated Dystopia/iOS-compatibility workflow.
