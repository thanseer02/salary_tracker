# Refactor Report

## Status

**Partial; the requested whole-app refactor is not complete.** The slices
listed below are implemented and verified. Do not treat this report as
acceptance of the remaining architecture, API, white-label, or profiling
requirements.

## Size snapshot

The Step 0 inventory recorded 198 Dart files and 29,114 Dart lines in `lib/`.
The previous feature slices measured 211 Dart files and 29,549 lines. After
adding ViewModel classes for every feature folder, the current tree has 225
Dart files and 29,589 lines. Compared with the Step 0 inventory, net change
is **+27 Dart files and +475 lines**. This aggregate includes moved/new files,
formatting, and work from the entire refactor session; it is not a pure
before/after measurement of this feature slice.

No package dependency was removed. No performance trace was captured.

## Completed slices

- Centralized catalog source files and introduced mock-to-`Product` mapping;
  preserved local image assets in Search/Product List.
- Added Home repository wiring and moved its mock inputs to `lib/data/mock/`.
- Added repository boundaries for saved addresses, notifications, rewards,
  and product detail; presentation files no longer import their mock fixtures.
- Categories now use the loaded catalog provider instead of importing the
  category mock list directly.
- Expanded `scripts/check_rules.sh` to detect the requested direct mock
  imports, image URLs, and prohibited constructors.
- Added focused repository tests for Home, addresses, notifications, rewards,
  and product detail.
- Added a `view_model/` directory and a `ViewModel` subclass to each feature
  folder. Existing feature-specific ViewModels were retained.
- Kept mock selection centralized in
  `lib/providers/dependencies.dart`; API selection remains unavailable for
  domains without an API implementation.

Notable moved/deleted sources include legacy catalog files under
`lib/data/catalog/`, feature-local dummy-data files now under
`lib/data/mock/`, and superseded category/Home widgets. The worktree contains
the full move/delete diff; no package removals were made.

Deleted/superseded paths:

- `lib/config/app_config.dart` (relocated to `lib/configs/app_configs.dart`).
- `lib/data/catalog/catalog_dummy_data.dart`,
  `catalog_models.dart`, and `catalog_repository.dart` (legacy catalog system
  removed); `lib/data/repositories/mock_catalog_repository.dart` was moved to
  `lib/data/mock/mock_catalog_repository.dart`.
- Feature-local data files:
  `features/addresses/data/saved_addresses_dummy_data.dart`,
  `features/categories/data/categories_dummy_data.dart`,
  `features/categories/data/products_list_dummy_data.dart`,
  `features/home/data/hero_banner_data.dart`,
  `features/home/data/home_dummy_data.dart`,
  `features/home/data/home_sections_data.dart`,
  `features/notifications/data/notifications_dummy_data.dart`,
  `features/product_detail/data/product_detail_dummy_data.dart`, and
  `features/rewards/data/earn_points_dummy_data.dart` were relocated under
  `lib/data/mock/`.
- Superseded widgets:
  `features/categories/widgets/brands_list_panel.dart`,
  `subcategory_grid_panel.dart`, `features/home/widgets/hero_image_section.dart`,
  and `sale_ticker_strip.dart`.

Model consolidation included moving Home section models into
`features/home/model/home_section_models.dart`, moving notification and
reward fixture types into their feature `model/` folders, and moving product
detail fixture type definitions into
`features/product_detail/model/product_detail_models.dart`.

## Quality gates

| Check | Result | Evidence |
|---|---|---|
| `fvm flutter analyze` | PASS — no issues found | Command run after the repository/UI changes |
| `fvm flutter test` | PASS — all tests passed | Full suite run after the latest code changes |
| `bash scripts/check_rules.sh` | PASS — all automated rules passed | Latest rules-check execution |
| Profile-mode Home/product-list/product-detail frame times | NOT MEASURED | No profiling device/trace available; values are not invented |

## Rule checklist status

`docs/RULES_CHECKLIST.md` is the authoritative verbatim checklist. The rule
IDs below are not silently treated as satisfied by the green analyzer/tests:

| Status | Rule IDs | Evidence / remaining work |
|---|---|---|
| PASS | R-001, R-002 | All Flutter/Dart validation commands in this work used FVM. |
| PASS | R-015, R-019 | Endpoint details were not guessed; see `REFACTOR_PLAN.md` and `API_INTEGRATION.md`. |
| PASS | R-026 | Documentation deliverables were explicitly requested. |
| PASS | R-049 | Existing code/docs and prior art were inspected before these changes. |
| PASS | R-062 | Analyzer, full tests, and `scripts/check_rules.sh` all ran successfully. |
| FAIL | R-003, R-004 | No dedicated secret/credential audit was performed for this partial report. |
| FAIL | R-005, R-006 | The full tree is not normalized; legacy `data/`, `models/`, `repositories/`, and mixed feature layouts remain. |
| FAIL | R-007–R-014 | The architecture-wide ViewModel/repository/code-generation requirements have not been completed. New mock interfaces are not API implementations. |
| FAIL | R-016–R-018, R-020 | API execution/header/session behavior was not implemented for the deferred contracts. |
| FAIL | R-021 | Mock data remains in use and must not be deleted before all domains are migrated. |
| FAIL | R-022–R-024 | A whole-app prohibited-pattern audit was not completed; prior core edits were authorized for this refactor. |
| FAIL | R-025 | The overall tree and files have not yet been reduced to the final minimum. |
| FAIL | R-027–R-031 | Responsive sizing, all color tokens, and complete theme compliance were not audited app-wide. |
| FAIL | R-032–R-035 | Routes are still a string-keyed map plus a separate route factory; typed route consolidation is outstanding. |
| FAIL | R-036–R-037 | Shared component consolidation and backwards-compatibility audit are incomplete. |
| FAIL | R-038–R-039 | Presentation copy/localization parity were not audited app-wide. |
| FAIL | R-040–R-044 | Shared utility, loading/empty state, and pagination requirements remain incomplete. |
| FAIL | R-045–R-048 | Layout/number-formatting audit remains; OpenSans and 428×926 were explicit user choices that differ from documented defaults. |
| FAIL | R-050–R-056 | Full file-scope, header, pagination, inline-copy, ViewModel coupling, and duplicate utility audits remain. |
| FAIL | R-057–R-061 | Individual validation checklist items (including secrets, generated models, all routes, and full UI standards) have not all been verified. |

The automated rules script currently passes its implemented checks; this does
not imply that every documentary rule above passes.

## Performance, intentional deferrals, and open work

- Performance measurements are deferred until the profiling device is
  available.
- API endpoint, request, response, and pagination contracts remain
  unconfirmed. API implementation must wait for them.
- White-label setup documents the existing static Lumora config. Client build
  flavors and migrating every widget to `BrandConfig` remain outstanding.
- No packages were removed because the broad usage/platform audit is
  incomplete.
- A second `ProductDetailScreen` implementation, typed navigation, global
  image/button/product-card consolidation, and the complete feature target
  tree remain outstanding.
- Other inline dummy values, state approaches, unused assets/packages, and
  loading/empty/error states still require a feature-by-feature audit.

## Current tree

The full target is in `docs/TARGET_STRUCTURE.md`. The actual tree still
contains legacy locations (`lib/data/catalog/`, `lib/data/models/`,
`lib/data/repositories/`, `lib/data/providers/`, and mixed feature layers)
alongside the new `lib/configs/`, `lib/data/mock/`, and selected feature
`model/`/`repo/` folders. It therefore does not yet match the target exactly.
