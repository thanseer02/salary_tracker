# White-label client flavors

The client registry at `brands/clients.json` drives Android product flavors and the generated iOS schemes/configurations. The Flutter app receives the same client ID through `--dart-define=BRAND=<id>` and loads `brands/<id>/brand.json` into `BrandConfig` before app startup. Native IDs and display names are configured natively; they are not duplicated in Dart. Brand JSON owns theme tokens, font family, logo and splash asset paths, currency, locale, feature flags and API base URL. Firebase initialization is enabled only when configured.

## Current clients

<!-- same source registry as README -->

| Client ID | Flavor / scheme | Display name | Android ID (debug / release) | iOS bundle ID | Firebase | Status |
|---|---|---|---|---|---|---|
| `lumora` | `lumora` | Lumora | `com.lumora.ecommerce.dev` / `com.lumora.ecommerce` | `com.lumora.ecommerce` | none | current |
| `lumoraAtelier` | `lumoraAtelier` | Lumora Atelier | `com.lumora.atelier.dev` / `com.lumora.atelier` | `com.lumora.atelier` | none | sample |

Android debug uses `.dev`; release uses the registered application ID. Xcode schemes use the exact, case-sensitive `flavorName`.

## Run and build a client

Run directly with Flutter:

```bash
fvm flutter run --flavor lumora --dart-define=BRAND=lumora
fvm flutter run --flavor lumoraAtelier --dart-define=BRAND=lumoraAtelier
```

Convenience script accepts `[debug|profile|release]` (defaults to debug):

```bash
scripts/run_client.sh lumora
scripts/run_client.sh lumoraAtelier profile
```

Build directly, or use `scripts/build_client.sh <client_id> <apk|appbundle|ipa>`:

```bash
fvm flutter build apk --flavor lumora --dart-define=BRAND=lumora
fvm flutter build appbundle --flavor lumoraAtelier --dart-define=BRAND=lumoraAtelier
fvm flutter build ios --flavor lumoraAtelier --no-codesign --dart-define=BRAND=lumoraAtelier
scripts/build_client.sh lumora apk
scripts/build_client.sh lumoraAtelier appbundle
scripts/build_client.sh lumora ipa
```

The script prints the resulting artifact path. iOS IPA and Android release distribution require client signing credentials. `.vscode/launch.json` and `.idea/runConfigurations/` contain client/mode launch entries.

## Add a client

1. Run `scripts/new_client.sh` with no arguments. It asks one by one for the client ID, native display name, Flutter app title, Android and iOS IDs, each feature toggle, home section order, design dimensions, font, currency, locale, optional API/contact values, color JSON, logo/splash/icon files, optional Firebase project/files, and deep-link values. Every question ends with an example answer. Enter accepts displayed defaults; blank skips nullable options.
2. File prompts accept quoted paths, including paths with spaces. Color JSON must contain complete `lightColorScheme` and `darkColorScheme` objects; an existing client `brand.json` is a valid source. The app icon must be a square PNG at least 512×512 pixels. If you have a JPEG icon, export or convert it to PNG first; invalid icon paths or images will prompt you again instead of ending the wizard.
3. Firebase is optional and defaults to off. If enabled, provide a Firebase project ID, `google-services.json`, and `GoogleService-Info.plist`. The wizard warns if Android config is missing release or `.dev` package entries.
4. The wizard adds the client to `brands/clients.json`, creates `brand.json` and its client folder, copies supplied art and Firebase files, creates native/IDE configs, refreshes the README table, generates the Xcode scheme, and attempts platform asset generation. If Flutter tooling is unavailable, it prints the retry command.
5. Review the generated config and native files, replace placeholders, and configure signing as described below. Never commit certificates, profiles, keystores, or Firebase files.
6. Run `scripts/check_flavors.sh`, `scripts/check_docs.sh`, Flutter analyze/tests, then run and build the client on available targets.
7. Replace store listing TODOs in `brands/<id>/store/README.md`, verify legal/support URLs and final artwork, then submit using the client’s signing and store accounts.

## Remove a client

Run `scripts/remove_client.sh`. Select an ID from the displayed list, then type the same ID at the confirmation prompt. The primary `lumora` client cannot be removed. The command unregisters the client and removes its generated brand, Android, iOS, Flutter asset, and IDE configuration files, then refreshes the README client table. Back up any client-specific files you want to keep before confirming; Firebase files under the client folder and Android source set are removed too. This only cleans the local project and does not remove an app or Firebase project from its provider account.

## Native configuration details

### Android

`android/app/build.gradle.kts` uses Kotlin DSL and reads `brands/clients.json`. AGP 9.1.1 in this repository rejects the legacy `resValue` API, so the app label is supplied by per-flavor `android/app/src/<id>/res/values/strings.xml`; the manifest label references `@string/app_name`. Deep-link scheme and host are Gradle manifest placeholders from the registry. Flavor icons and splash resources live under each Android source set. The Google Services plugin is applied for the selected flavor only when its `google-services.json` exists.

Copy `brands/<id>/key.properties.example` to the ignored `brands/<id>/key.properties`, fill in `storePassword`, `keyPassword`, `keyAlias` and `uploadStoreFile`, and put the keystore at the referenced path. Gradle uses that flavor’s properties for release signing. With no key file it falls back to debug signing for development; do not publish that artifact.

### iOS

`scripts/ios_flavors.rb` uses the `xcodeproj` gem and registry to generate three target/project configurations, `ios/Flutter/<id>-<Mode>.xcconfig` files, shared schemes and per-client app icon/storyboard selection. `ios/Runner/Info.plist` reads display name, URL scheme and launch storyboard from build settings. A Run Script phase copies `brands/<id>/firebase/GoogleService-Info.plist` into the app when present.

Signing steps in Xcode:

1. Open `ios/Runner.xcworkspace`.
2. Select Runner target → **Signing & Capabilities**.
3. For each `Debug-<id>`, `Profile-<id>` and `Release-<id>` configuration, select the client team and the matching provisioning profile, or enable automatic signing for development.
4. Keep distribution certificates and provisioning profiles in Xcode or CI secret storage; do not add them to the repository.

The generated xcconfig contains blank `DEVELOPMENT_TEAM` and `PROVISIONING_PROFILE_SPECIFIER` fields for the project owner to configure.

### Firebase

Both registered clients currently have `firebaseProject: null`, and their `brands/<id>/firebase/README.md` documents that Firebase is not configured. Do not create fake config files. When a Firebase project is provisioned, put Android config at `android/app/src/<id>/google-services.json` and iOS config at `brands/<id>/firebase/GoogleService-Info.plist`, set the registry project ID and `firebaseEnabled`, then check the flavor. These files are ignored by Git; never commit credentials.

## Mock data and APIs

All clients still use mock repositories; `useMockData` remains `true` in `lib/providers/dependencies.dart`. API base URL is read from brand config by `lib/helpers/url_helpers.dart`, but a URL alone does not switch repository implementations. See [API integration status](API_INTEGRATION.md) before connecting real services. Set `featureFlags.rewards` to `false` to hide the home rewards banner. Other flags and `homeSectionOrder` are not enforced across all screens yet, and this flag does not remove reward references from every other screen.

## Scripts

| Script | Arguments | Example |
|---|---|---|
| `scripts/run_client.sh` | `<client_id> [debug|profile|release]` | `scripts/run_client.sh lumoraAtelier profile` |
| `scripts/build_client.sh` | `<client_id> <apk|appbundle|ipa>` | `scripts/build_client.sh lumoraAtelier appbundle` |
| `scripts/new_client.sh` | no args for wizard, or `<client_id> "<Display Name>" <bundle_id>` | `scripts/new_client.sh` |
| `scripts/remove_client.sh` | no arguments; interactive selection and confirmation | `scripts/remove_client.sh` |
| `scripts/generate_assets.sh` | `<client_id>` | `scripts/generate_assets.sh lumoraAtelier` |
| `scripts/check_flavors.sh` | no arguments | `scripts/check_flavors.sh` |
| `scripts/check_docs.sh` | no arguments | `scripts/check_docs.sh` |

## Flavor troubleshooting

| Problem | Check |
|---|---|
| Flavor not found | Match `flavorName` case exactly in `brands/clients.json`; rerun `scripts/check_flavors.sh`. |
| Wrong bundle/application ID | Check registry IDs; Android debug appends `.dev`, iOS uses `iosBundleId`. Regenerate Xcode configs with `ruby scripts/ios_flavors.rb`. |
| Missing `google-services.json` | Keep Firebase project null or add the real file under `android/app/src/<id>/`; no placeholder JSON is valid. |
| Icon not updating | Replace source icon and run `scripts/generate_assets.sh <id>`, uninstall the old app, then rebuild. |
| Scheme not shared | Confirm `<id>.xcscheme` exists under `xcshareddata/xcschemes`; run `ruby scripts/ios_flavors.rb` and inspect `xcodebuild -list`. |
| Signing errors | Configure matching team/profile in Xcode and client key properties for Android release. `--no-codesign` only verifies compilation. |
| Old app name | Check Android source-set `strings.xml`, iOS xcconfig `APP_DISPLAY_NAME`, and `CFBundleDisplayName` substitution. Remove the old installation if necessary. |
| Two flavors overwrite each other | Use different registry application IDs/bundle IDs. Android debug suffix is `.dev`; do not reuse a client’s ID. |
| Wrong brand theme/assets | Make `--dart-define=BRAND=<id>` match `--flavor <id>` and verify JSON asset paths are listed in `pubspec.yaml`. |


## Post-Order Mini-Game Compliance Note
- All post-order mini-games (`memory`, `wheel`, `scratch`) are free to play with fixed, non-purchasable rewards (no paid entry, no cash prizes).
- Clients should configure `ScratchGameConfig.termsText` (e.g. `"Terms apply. Free to play, prizes vary."`) and review local promotional rules for their target market.
