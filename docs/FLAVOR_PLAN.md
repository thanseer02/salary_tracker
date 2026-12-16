# Client flavor plan and verification

## Initial inspection

Completed before implementation. Android uses Kotlin DSL at `android/app/build.gradle.kts`, namespace/application ID `com.lumora.ecommerce`, and the main manifest label previously used a hardcoded value. iOS uses the Runner target, one Runner scheme and Debug/Release/Profile configurations, Flutter xcconfigs, and bundle ID `com.lumora.ecommerce`; its display name is now sourced from build settings. No client Firebase configuration or signing credentials were present. The real package prefix is `com.lumora`.

## Final registry

`brands/clients.json` is the single client registry. It contains `lumora` (current) and `lumoraAtelier` (context-based sample). Their IDs are `com.lumora.ecommerce` and `com.lumora.atelier` respectively. Android debug suffixes `.dev`; iOS bundle IDs and Android release IDs use registry values. Neither client configures Firebase. Generated placeholder assets are provided for Lumora Atelier.

## Implemented files and flow

- Android product flavors load from registry in `android/app/build.gradle.kts`. Labels use per-flavor `strings.xml` because this project’s AGP 9.1.1 rejects `resValue`. Manifest deep links use per-flavor placeholders.
- `scripts/ios_flavors.rb` generates the per-client xcconfigs, shared schemes, build configurations, app icon/build setting selections, and optional Firebase plist copy phase.
- `lib/main.dart` loads `brands/<id>/brand.json` selected by `--dart-define=BRAND`; `BrandConfig` supplies theme and runtime branding fields. Native application/bundle identifiers and display names remain native settings.
- Scripts: `run_client.sh`, `build_client.sh`, `new_client.sh`, `generate_assets.sh`, `check_flavors.sh`, `check_docs.sh`.
- Documentation: root README, `WHITE_LABEL_GUIDE.md`, `BRAND_CONFIG_REFERENCE.md`, and `brands/_template/README.md`.
- Hooks/CI: tracked `.githooks/pre-commit`, GitHub Actions docs check, and PR checklist. Activate local hook with `git config core.hooksPath .githooks`.

## Verification record

Verified on 2026-12-11 with Flutter 3.50.0 and Xcode 27.2 (build 27B52), subject to the current session's tooling access:

- Earlier in this implementation, before pruning placeholder clients, Android debug APK and iOS `--no-codesign` builds succeeded for all four temporarily generated sample flavors. APK metadata and Lumora iOS Info.plist were inspected. The temporary placeholder clients were subsequently removed and are not part of the final registry.
- The final registry and generated files were reconciled to two clients. `ruby scripts/ios_flavors.rb` completed. `xcodebuild -list` could not be re-run in this session because Xcode could not write Swift module cache under `/Users/tanseer/.cache` and simulator services were unavailable.
- The current tool session could not start FVM Flutter commands: FVM attempted to update its engine stamp under `/Users/tanseer/fvm/versions/3.50.0`, outside the writable workspace. Therefore final-state Flutter analyze, tests, per-client builds, APK/Info.plist metadata checks, and documented command execution for both registered flavors are **Not verified in this final state**.
- Device/simulator side-by-side install and visual icon/theme comparison are **Not verified**. Earlier environment inspection found no available iOS simulator runtime. Signing and Firebase are **Not verified** because client credentials/configuration are absent.

## Open operational requirements

Before distribution, replace placeholder Lumora Atelier art, obtain client-approved identifiers/deep-link domains, configure signing and provisioning, provision Firebase if required, and run the verification commands above in a toolchain environment with writable Flutter/Xcode caches and an available device or simulator. Feature flags and home section order are not fully enforced across UI; mock repositories remain the active data source.
