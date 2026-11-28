# Slide 7.0.2 — Codemagic iOS 12 build

This package combines the Slide Runtime OAuth source patch with a Codemagic workflow based on the supplied iOS 12 build script.

## OAuth mode

The build keeps Slide's own OAuth flow. It does **not** impersonate Dystopia and does not change the callback to `dystopia://response`.

- OAuth Client ID, redirect URI, and developer name are editable in **Settings → General → Reddit API**.
- The default redirect remains `slide://ccrama`.
- Register the exact redirect URI in the Reddit Installed App configuration.
- Reddift's source is pinned by `Podfile.lock`; `Podfile` applies `patches/reddift-oauth.patch` after `pod install`.
- Each token retains the Client ID used to create it, so changing the current setting does not silently change the credentials used for refresh/revoke.

## Targets

The workflow removes Apple Watch, WidgetKit, WidgetConfigIntent, and screenshot-automation targets. It explicitly preserves the **Open in Slide** action extension and verifies that `Open in Slide.appex` is embedded in the built app before packaging.

## Run on Codemagic

1. Commit the complete project contents, including `codemagic.yaml`, `scripts/`, `patches/`, `Podfile`, and `Podfile.lock`, to the `main` or `develop` branch.
2. Create/select the Codemagic application for this repository and enable the `build-slide-ios12` workflow.
3. Start a build. The workflow installs `xcodeproj`, removes unsupported targets, applies source compatibility changes, runs `pod install`, builds arm64 for iOS 12, and packages two artifacts:
   - `Slide_iOS12_unsigned.ipa` — unsigned package.
   - `Slide_iOS12.ipa` — package whose Mach-O binaries receive an ad-hoc `ldid` signature for jailbreak/AppSync-oriented installation.
4. Inspect `build.log` and `pods.log` if the build fails.

## Important limitations

- The workflow has not been executed on Codemagic in this environment. The source and workflow scripts were syntax-checked locally, and the Reddift patch was dry-run/applied against the supplied Reddift source. An actual Xcode 16 build is not claimed.
- An `ldid` signature is not an App Store signature. The second IPA is intended for a compatible jailbroken device with AppSync Unified (or an equivalent installation/signature setup).
- iCloud fetch/save entry points are disabled in this build because the supplied project does not provide the required iCloud container entitlement. Other Slide features are not intentionally removed by that change.
- The final test is installation and first launch on the iPad Air 1, followed by a fresh Reddit login using the Client ID and exact redirect URI registered for the Installed App.


OAuth note: authorization is sent to `https://old.reddit.com/api/v1/authorize`; the login screen offers Copy link and Open in Safari. The configured default callback is `dystopia://response`.

## Pro unlock + donation (this build)
- `SettingValues.swift`: `isPro` is forced to `true` on every settings load.
- `VCPresenter.proDialogShown`: never shows the purchase screen.
- `SettingsViewController.didPro`: heart button in Settings opens a donation dialog (PayPal / GitHub Sponsors of the author). Donations are voluntary and do not affect features.
- `RedditObjects/SubmissionObject.swift`: Reddit gallery posts without a `preview` object now get banner/thumbnail previews built from `gallery_data` + `media_metadata` (first image in gallery order; also checks crosspost parent).
