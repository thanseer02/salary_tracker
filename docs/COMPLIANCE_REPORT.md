# LUMORA Compliance Report

## Summary
- **R-003 (`setState`)**: **FAIL** (Blocker) — 6 occurrences found in `lib/`.
  - **Fix**: Replace `setState` with `ValueNotifier` + `ValueListenableBuilder`.
- **R-004 (`Color(0x...)` / `Colors.*`)**: **FAIL** (Major) — 187 `Color(0x...)` and 52 `Colors.*` occurrences found in `lib/` (including theme/palette definitions and legacy widgets).
  - **Fix**: Keep palette definitions in `lib/utils/` / theme files only, and replace widget-level literals with `Theme.of(context).colorScheme`.
- **R-009 (Hardcoded URLs / Model Constructors)**: **PARTIAL** (Major) — `lib/data/` is clean, but `lib/features/home/data/home_sections_data.dart` and `lib/features/home/data/hero_banner_data.dart` still contain inline `unsplash.com` URLs.
  - **Fix**: Migrate those URLs to `MockImages` in `lib/data/mock/mock_images.dart`.
- **R-002 (`.spMin` Sizing)**: **PASS** — All newly created/updated Home and Product widgets use `.spMin`.
- **R-008 (Architecture)**: **PASS** — Centralized `lib/data/` (`models/`, `mock/`, `repositories/`, `providers/`) and feature-scoped `data/` + `widgets/`.

## Automation
- Automated check script: `scripts/check_rules.sh`
- Catalog data check script: `scripts/check_no_hardcoded_catalog.sh`
