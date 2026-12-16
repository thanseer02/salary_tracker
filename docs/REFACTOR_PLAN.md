# Refactor Plan — Step 0

## Scope and guard

The required read-and-plan stage is complete. Application changes have since
started in feature-sized slices; this document now records both the Step 0
baseline and the current implementation status. The code refactor is not
complete. The user has resolved the architecture and design decisions listed
in **Confirmed decisions**.

## Baseline inventory

- `lib/` contains 198 Dart files and one ARB source file; the Dart sources
  currently total 29,114 lines.
- The source tree includes `config/`, `data/`, `features/`, `helpers/`,
  `l10n/`, `models/`, `providers/`, `services/`, `utils/`, and `widgets/`.
- `features/` contains 20 feature directories. Several use the documented
  `view/`, `view_model/`, `model/`, `repo/` layers, while others use
  `widgets/`, `sections/`, or `data/`.
- `scripts/check_rules.sh` currently checks `setState`, color literals, and
  URLs/model constructors, but it does not yet enforce the requested mock
  import boundary.
- `pubspec.yaml` declares dependencies that are not directly imported by
  `lib/` or `test/`; they are candidates for usage/platform verification, not
  yet approved removals.
- `assets/` contains four SVG files, `error-icon.png`, and `splash_bg.jpg`.
  `error-icon.png` has no literal reference in `lib/`; dynamic asset usage and
  platform references still need checking before deletion. Other assets are
  referenced or used by the shared theme/widget code.
- The checkout is clean at the start of planning.

## Baseline quality gates (before code edits)

Commands were run through the configured FVM SDK:

| Check | Result |
|---|---|
| `fvm flutter analyze` | Exit 1: 8 diagnostics (1 warning for unused import in `lib/main.dart`; 7 infos, including missing annotations/types and deprecated generated localization APIs). |
| `fvm dart format --output=none --set-exit-if-changed lib/ test/` | Exit 1: 47 of 207 files would be formatted. The check did not modify source files. |
| `fvm flutter test` | Exit 1: 24 passed; `test/widget_test.dart` fails because `SharedPreferencesAsyncPlatform` is unset when `AdaptiveTheme` initializes. |
| `bash scripts/check_rules.sh` | Exit 1: finds seven `setState` uses, widget-level Colors/Color literals, and false positives from model names/method calls plus actual catalog mock constructors outside `lib/data/mock/`. |

These are baseline failures; they are not yet attributed to the refactor.

## Confirmed decisions

- Keep mock-backed repository interfaces and central mock data now; defer API
  implementation and endpoint-specific documentation until API contracts are
  supplied. API endpoint/request/response cells will remain explicitly
  unconfirmed rather than guessed.
- Use the repository-backed `Product` as the canonical product model. Map the
  existing local-asset catalog into that model so Search and Product List keep
  their current assets and product content.
- Keep all mock data in `lib/data/mock/`.
- Use `model/`, `repo/`, `view/`, and `view_model/` as feature layers, while
  retaining existing feature-local `widgets/` and `sections/` subfolders.
- Use 428 × 926 as the canonical ScreenUtil design size.
- Use typed route names and typed arguments in one route table.
- Consolidate button usages on `LumoraButton` to preserve current styling.
- The user authorized required app-wide/core file changes despite narrower
  modification limits in the documentation.
- Use OpenSans as explicitly selected by the user; this intentionally replaces
  the documented Cormorant Garamond + Inter typography.
- Future client flavors will be added later; retain the current Lumora brand
  as the initial configuration without inventing other clients.
- Treat the existing `CheckoutScreen` as the sole bag flow; do not add a
  separate bag screen.
- Performance traces are deferred because the profiling device is not yet
  available. Do not report invented before/after frame-time values.

## Current tree versus documented target

| Current location / pattern | Target from docs | Planned action |
|---|---|---|
| `lib/config/app_config.dart` | `lib/configs/app_configs.dart` in Architecture Source of Truth | Move and rename to the documented path, preserving present values pending client configuration. |
| `lib/data/catalog/` | Feature `model/` + `repo/` with centralized `lib/data/mock/` | Move interfaces/domain logic into feature layers and all dummy data/Mock implementations into `data/mock/`. |
| `lib/data/models/`, `lib/data/repositories/`, `lib/data/providers/` | Feature `model/` + `repo/`; global `providers/` | Move each domain model/interface into feature layers, Mock implementations into `data/mock/`, and registrations into the documented global provider layer. |
| `lib/features/*/data/` | Central `lib/data/mock/` plus feature `model/` and `repo/` | Move all dummy data into `data/mock/`; move non-dummy domain model and interface code into the documented feature layers. |
| `lib/features/*/widgets/`, `sections/` | Retained feature-local `widgets/` and `sections/`; reusable atomic UI belongs to `lib/widgets/` | Keep feature-only presentation groups; promote shared components only after verifying identical design and behavior. |
| Existing `features/` with mixed layouts | Each feature uses `model/`, `repo/`, `view/`, `view_model/` | Normalize feature folders while retaining the exact sample directory and filename conventions. |
| `lib/utils/routes.dart` with string route keys plus a separate route factory | One typed route table in `lib/utils/routes.dart` | Consolidate route registration using typed names and typed destination arguments. |
| Existing `lib/l10n/` generated files | `lib/l10n/` ARB localization | Keep localization under the documented name; generated files remain generator-owned. |

## Files and domains identified for consolidation

### Duplicate or competing implementations

1. **Product detail screen**: both
   `lib/features/product/view/product_detail_screen.dart` and
   `lib/features/product_detail/view/product_detail_screen.dart` declare a
   `ProductDetailScreen` with the same route name. The route table currently
   imports and registers the `product_detail` screen; the `product` screen
   consumes the newer `Product` catalog model and its own ViewModel. Preserve
   the currently registered UI behavior while consolidating; verify all route
   and test call sites before removing the unregistered implementation.
2. **Catalog data/model systems**:
   `lib/data/catalog/catalog_models.dart` and
   `lib/data/catalog/catalog_dummy_data.dart` provide a static catalog
   alongside `lib/data/models/{brand,category,product}.dart`,
   `lib/data/mock/{mock_brands,mock_categories,mock_products}.dart`, and
   `lib/data/repositories/{catalog_repository,mock_catalog_repository,api_catalog_repository}.dart`.
   `features/products_list` and `features/search` still read the static
   `data/catalog` system, while categories and the newer product view use the
   repository/provider system.
3. **Product cards**: `features/home/sections/home_product_card.dart` and
   `features/categories/widgets/product_grid_card.dart` have separate card
   layouts/data sources. Consolidate only after mapping the distinct home and
   grid presentation requirements so visible design does not change.
4. **Network images**: `widgets/app_network_image.dart`,
   `utils/app_build_methods.dart::buildCachedNetworkImage`, and direct
   `CachedNetworkImage` usages coexist. Migrate call sites to the one shared
   widget after matching sizing, errors, placeholders, and clipping.
5. **Buttons**: `widgets/app_button_widget.dart`, `widgets/custom_button.dart`,
   and `widgets/lumora_button.dart` coexist. The current forms mostly use
   `LumoraButton`; the architecture/component documents call out `AppButton`.
   Canonical choice needs the component-rule resolution below.
6. **Home dummy sources**: `features/home/data/home_dummy_data.dart`,
   `hero_banner_data.dart`, and `home_sections_data.dart` overlap with
   `lib/data/mock/` for catalog/banner content. Some home-only editorial,
   promo, trust, and section-layout data is not yet centralized.
7. **Product review screens/data**: the product-detail review section and
   `features/reviews/view/product_reviews_screen.dart` both consume
   `productDetailReviews`; check whether these are a detail preview and a
   separate full-screen destination before any merge.
8. **Category/brand components**: `brands_pane.dart` and
   `brands_list_panel.dart` are similar but have distinct call sites; inspect
   their rendered behavior before deciding whether one can replace the other.

### Candidate dead or unused code (not deleted in Step 0)

These are candidates based on repository-wide references, not deletion
decisions:

- `lib/data/mock/data_audit.dart` (`DataAudit.run` has no call site found).
- `lib/utils/app_build_methods.dart::buildCachedNetworkImage` (no call site
  found; direct network-image components are also present).
- `lib/features/product/view/product_detail_screen.dart` and
  `product_detail_view_model.dart` are not registered in `utils/routes.dart`;
  verify direct test and navigation references during implementation.
- `lib/features/categories/data/` and other feature `data/` directories need
  call-site and data-ownership review before moving/deleting.
- `assets/images/error-icon.png` has no literal reference found in Dart.
- Declared packages with no direct `lib/`/`test/` import are candidates only:
  `cupertino_icons`, `json_serializable`, `json_annotation`, `path_provider`,
  `path`, `permission_handler`, `device_info_plus`, `file_picker`,
  `image_picker`, `url_launcher`, `package_info_plus`, `firebase_messaging`,
  `flutter_local_notifications`, `firebase_core`, `lottie`,
  `responsive_framework`, and `flutter_datetime_picker_plus`. Check build
  tooling, platform configuration, generated code, and transitive/platform
  usage before changing the manifest or lockfile.

## Planned implementation order

1. Freeze the accepted architecture, sizing target, route typing, and brand
   config format; update the target tree and this plan if needed.
2. Record analyzer/test/rules baselines with the project's FVM SDK and run the
   rules script. Do not repair unrelated baseline failures during a feature
   step.
3. Establish one client `BrandConfig`, shared theme tokens, and DI/repository
   registration without changing visible values.
4. Consolidate models and repository/data sources one domain at a time:
   catalog and home first, then auth/user, orders/addresses, wishlist/bag,
   notifications, and rewards. Keep all dummy data under the approved mock
   directory and preserve JSON-ready domain models. Defer API implementations
   until contracts are supplied.
5. Consolidate shared image, product card/detail, bag/wishlist, section header,
   and button components; migrate their callers feature by feature.
6. Normalize feature directories and file names to the approved tree, updating
   imports and routes in small batches.
7. Remove confirmed dead code, assets, and dependencies only after repository
   reference and platform/build checks.
8. Update API integration and white-label docs, and add the requested rules
   check. Mark every unknown API contract as TBD rather than assuming it. Run
   formatting, analyze, tests, and the rules script after every feature step.
9. Profile Home scrolling, product listing, and product detail before/after on
   the same device/profile setup. Do not invent frame numbers if no profile
   device or baseline trace is available.
10. Produce the final report with measured deltas, exact evidence, known
    exclusions, and final tree.

## Deferred by user

- API implementation and endpoint contracts are deferred; the final API
  integration document for this phase will enumerate repository methods and
  mock sources while marking remote endpoint/request/response details TBD.
- White-label client flavors beyond the existing Lumora config are future
  work.
- Profile-mode frame-time comparisons are deferred until a profiling device
  is available; the report will state that exact metrics are unavailable.

## Implementation status after the first feature slices

Completed slices: centralized catalog inputs and repository mapping; Home
repository/provider wiring; notification, saved-address, rewards, and product
detail mock repository boundaries; category screen reads from the catalog
provider; shared mock import rules; selected state/theme cleanup.

Most recent verification: `fvm flutter analyze`, `fvm flutter test`, and
`bash scripts/check_rules.sh` all pass. Focused mock repository tests cover
addresses, notifications, rewards, product detail, and Home. This validates
the current changes only; it does not mean every item in the original refactor
request is complete.

Still outstanding: normalize every feature to the target tree; migrate all
remaining inline/dummy values and feature state to repositories; remove the
competing product-detail implementation; typed route table; global
BrandConfig-only styling; shared image/product-card/button consolidation;
asset/package audit and removals; API repository skeletons for all newly
introduced interfaces; complete per-rule evidence; and device-based profile
measurements. The current mock switch therefore cannot be disabled app-wide.
