# LUMORA End-to-End Test Report

## Summary
- **Date**: 2026-12-09
- **Flutter**: 3.50.0 (stable)
- **Dart**: 3.14.0 (DevTools 2.61.0)
- **Total Tests Run**: 9 (`8` passed, `1` failed, `0` skipped)
- **Line Coverage**: `1362 / 8198` lines (`16.6%`)
- **Overall Verdict**: **Not ready** (1 failing default smoke test `test/widget_test.dart`, 45 unformatted files, rule check violations in legacy `interceptors.dart` and `home_sections_data.dart` / `hero_banner_data.dart`, and low test coverage outside `lib/data/` and `otp_screen_test.dart`).

## Results by Area

| Area | Check / Test | Status | Notes |
|---|---|---|---|
| Static Analysis | `fvm flutter analyze` | **PASS (0 errors, 7 info)** | 7 `info` lints (`annotate_overrides` in `product_detail_view_model.dart:35`, `strict_top_level_inference` in `sp_helper.dart:80`, `app_build_methods.dart:57,72`, `extensions.dart:174`, `deprecated_member_use` in generated `app_localizations.dart:89,90`). |
| Formatting | `fvm dart format --output=none --set-exit-if-changed lib/ test/` | **FAIL** | 45 of 165 files have formatting diffs. |
| Rules Script | `bash scripts/check_rules.sh` | **FAIL** | `R-003` (`setState` in `lib/utils/interceptors.dart`), `R-004` (`Color(0x...)`/`Colors.*`), `R-009` (inline URLs in `home_sections_data.dart`, `hero_banner_data.dart`). |
| Unit Tests | `test/data/catalog_data_test.dart` | **PASS** | All catalog model, reference, discount, filter, and sort checks passed. |
| Widget Tests | `test/features/product/product_flow_test.dart` | **PASS** | `HomeProductCard` (no Add to Bag button) and `ProductActionBar` (add/increment/decrement/remove) passed. |
| Widget Tests | `test/features/signup/otp_screen_test.dart` | **PASS** | Wrong code error, `123456` navigation, timer display, and `1.3` text scale on `320x640` passed. |
| Smoke Test | `test/widget_test.dart` | **FAIL** | `Bad state: The SharedPreferencesAsyncPlatform instance must be set` (default Flutter counter test incompatible with `AdaptiveTheme` + `MyApp`). |
| Integration Tests | `integration_test/` on simulator/emulator | **Not run** | No `integration_test/` suite or running simulator session attached to this test run. |
| Performance / Release Builds | DevTools frame profiling, Android/iOS release builds | **Not run** | Not executed in this headless CLI run. |

## Prioritized Fix List
1. **Blocker — Fix or replace `test/widget_test.dart`**: Update `test/widget_test.dart` to mock `SharedPreferences` / test `MyApp` properly instead of the default counter smoke test.
2. **Major — Run `fvm dart format lib/ test/`**: Format the 45 files flagged by `dart format`.
3. **Major — Resolve `scripts/check_rules.sh` violations**: Migrate `lib/features/home/data/home_sections_data.dart` and `hero_banner_data.dart` URLs to `MockImages`, and replace `setState` in `lib/utils/interceptors.dart`.
4. **Minor — Fix 5 non-generated `info` lints**: Add `@override` on `ProductDetailViewModel.isLoading` and explicit return/parameter types in `sp_helper.dart`, `app_build_methods.dart`, and `extensions.dart`.
5. **Major — Expand test coverage above 70%**: Add widget tests for Home sections, Categories/Brands/Products listings, Bag/Checkout, Wishlist, and `integration_test/` flows.
