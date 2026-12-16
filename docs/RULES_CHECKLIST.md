# Rules Checklist

This checklist records the normative requirements found across the files in
`docs/`. Each quoted rule is verbatim; source notes identify its origin. Similar
requirements are kept where their wording or scope differs. Historical reports
are evidence of prior findings, not new requirements.

## Tooling and environment

- [ ] **R-001 — Project Bootstrap Guide, FVM**
  > All development operations **must** use FVM to ensure version consistency. The project specifies the Flutter version in `.fvmrc` or `.fvm/fvm_config.json`.
- [ ] **R-002 — Strict Development Rules, commands**
  > All commands must use `FVM` (Flutter Version Management).
  >
  > Use `fvm flutter ...` instead of `flutter ...`.
  >
  > Use `fvm dart ...` instead of `dart ...`.
- [ ] **R-003 — Project Bootstrap Guide, secrets**
  > No secrets (API keys, client secrets, sensitive URLs) should be hardcoded in any Dart file.
  >
  > All sensitive credentials must be stored in a `.env` file at the project root.
  >
  > The developer should keep `.env` excluded from source control (present in `.gitignore`) and provide instructions or keywords for dynamic loading.
- [ ] **R-004 — Strict Development Rules, credentials**
  > Never commit credentials, passwords, private keys, or system-sensitive endpoints to source control.
  >
  > Store configurations in the `.env` file and instruct the development environment on the required environment keywords.

## Architecture and data

- [ ] **R-005 — Architecture Source of Truth, directory structure**
  > All application source code resides under `lib/` and is divided logically as follows:
  >
  > `configs/`, `features/`, `helpers/`, `l10n/`, `models/`, `providers/`,
  > `services/`, `utils/`, and `widgets/`, as detailed in
  > `01_ARCHITECTURE_SOURCE_OF_TRUTH.md`.
- [ ] **R-006 — Feature Building Workflow, feature layers**
  > Create the directory structure under `lib/features/<new_feature_name>`:
  >
  > `model/`, `repo/`, `view/`, and `view_model/`.
- [ ] **R-007 — Architecture Source of Truth, view**
  > Constraint: Must never contain business logic, manual state manipulation, or API calls.
- [ ] **R-008 — Architecture Source of Truth, provider connection**
  > Created via `ChangeNotifierProvider` or `ChangeNotifierProvider.value` at the parent view level.
- [ ] **R-009 — Architecture Source of Truth, rebuilds**
  > Rebuilds must be optimized using `Consumer` or `Selector` elements to target specific UI sections.
- [ ] **R-010 — Architecture Source of Truth, ViewModel**
  > Must extend the abstract `ViewModel` base class (defined in `lib/providers/view_model.dart`).
- [ ] **R-011 — Architecture Source of Truth, ViewModel state**
  > Holds UI state variables (e.g. checkbox selections, current input text, lists).
  >
  > Exposes `getters` and `setters` that call `notifyListeners()` when values change.
  >
  > Invokes API functions in the repository and wraps execution in loading states.
- [ ] **R-012 — Architecture Source of Truth, repository**
  > Handled inside `features/<feature>/repo/` implemented strictly as **class extensions on `WebAPIService`** (e.g. `extension ProfileRepo on WebAPIService`).
  >
  > Extends the core API service client to provide clean semantic methods directly on `WebAPIService` instances (e.g. `WebAPIService().fetchProfileDetails(...)`).
  >
  > Translates network responses into structured Dart Models.
- [ ] **R-013 — Strict Development Rules, repository and model**
  > Always use the Repository + Model approach. Never invoke Dio/Http directly in the ViewModel or View.
- [ ] **R-014 — Strict Development Rules, code generation**
  > Run `build_runner` with `--delete-conflicting-outputs` to generate serialization code (`.g.dart` files).
- [ ] **R-015 — Strict Development Rules, API contracts**
  > Do not assume API contracts. If headers, methods, or request/response structures are missing, stop and request them immediately.
- [ ] **R-016 — API Integration Standard, unified execution**
  > All network operations are executed via a unified service client: **`WebAPIService`** (a Dio singleton found in `lib/services/web_api_services.dart`).
- [ ] **R-017 — API Integration Standard, execution path**
  > All endpoints must be executed via repository methods defined as extensions on `WebAPIService` that call `executeAPI` to leverage built-in response parsing, error mapping, and automatic loading handlers.
- [ ] **R-018 — API Integration Standard, header sequence**
  > You must dynamically chain all required header operations (e.g. `initTokenToHeader`, `initLangPrefToHeader`, `initTenantPrefToHeader`) sequentially using `.then()` inside the `methodToCall` Future. This guarantees that parameters are safely committed to the shared Dio request options object before the HTTP call launches:
- [ ] **R-019 — AI-Agent Execution Protocol, API contract verification**
  > Never guess or assume an API endpoint contract (URL, method, request payload, response mapping, or pagination options).
  >
  > Before integrating an API, the agent must ensure they have: Base URL / Environment details; Full Endpoint string; HTTP Method type; Representative Request JSON body; Representative Response JSON body; Pagination requirements.
  >
  > If any of these details are missing, stop immediately and trigger the **Agent Questionnaire** protocol.
- [ ] **R-020 — API Integration Standard, invalid-token behavior**
  > When an expired or corrupted session is validated:
  > - Invokes `signOutUser()` which clears the database and sets configuration properties back to defaults.
  > - Clears all cached user data stored in `SharedPreferences` (`SpHelper.clearAll()`).
  > - Forces navigation back to the login page via named routing, stripping any active navigation stack to prevent unauthorized back-scrolling.
- [ ] **R-021 — Removing Mock Data for Production API**
  > Delete `lib/data/mock/` (all mock lists and `mock_images.dart`).
  >
  > Delete `lib/data/repositories/mock_catalog_repository.dart`.
  >
  > In `lib/data/repositories/catalog_repository.dart`, set `const bool useMockData = false;`.
  >
  > In `lib/data/providers/catalog_providers.dart`, remove the `mock_catalog_repository.dart` import so `createCatalogRepository()` returns `const ApiCatalogRepository()`.
  >
  > Implement the endpoints in `lib/data/repositories/api_catalog_repository.dart`.
- [ ] **R-022 — Strictly Prohibited Anti-Patterns**
  > Constructing `Dio` or `Http` in a view or ViewModel, calling `executeAPI` or `dio` from a ViewModel, or referencing `WebAPIService` from a view.
- [ ] **R-023 — Strictly Prohibited Anti-Patterns**
  > Ensure all feature ViewModel classes extend `ViewModel` from `lib/providers/view_model.dart`.
- [ ] **R-024 — AI-Agent Execution Protocol, prohibited modifications**
  > Core networking components: `lib/services/web_api_services.dart` and `lib/services/_mixins_api.dart`.
  >
  > Base architecture files: `lib/providers/_base.dart`, `lib/providers/_mixins.dart`, and `lib/providers/view_model.dart`.
  >
  > Core utilities: `lib/utils/extensions.dart` and `lib/utils/app_build_methods.dart`.
- [ ] **R-025 — AI-Agent Execution Protocol, minimum files**
  > Only create the minimum necessary files required to implement the requested feature.
- [ ] **R-026 — AI-Agent Execution Protocol, scope documentation**
  > Do not create generic or empty business logic, coding standard, or project-scope documentation files by default.
  >
  > Agents or developers must only create detailed business logic, requirements, UI pattern, or coding practice files (e.g. `13_BUSINESS_LOGIC_AND_CODING_PRACTICES.md`) **only when** the developer has explicitly explained the specific project requirements, business rules, design specifications, and unique code practices for the new application being built on top of this base project.
  >
  > Always wait for explicit project configuration input before drafting scope-specific business docs.

## Layout, styling, and localization

- [ ] **R-027 — Strict Development Rules, responsive sizing**
  > Sizing must use `ScreenUtil` responsive units.
  >
  > CRITICAL: You must strictly use **only** the `.spMin` extension for all sizes, heights, widths, margins, paddings, border radiuses, and font sizes (e.g. `24.spMin`, `EdgeInsets.symmetric(horizontal: 24.spMin)`). Do **not** use other ScreenUtil extensions like `.w`, `.h`, `.r`, or `.sp`.
- [ ] **R-028 — Strict Development Rules, design dimensions**
  > Sizing must match the Figma design spec design size: `const Size(428, 926)` (configured in `main.dart`).
- [ ] **R-029 — UI Implementation Standard, text style**
  > Do not declare custom standalone `TextStyle` options in local widgets. Always import styles defined in `lib/utils/styles.dart` (e.g. `tsS14W400`, `tsS16W600`, `tsS22W600`) and apply `.copyWith()` for minor shifts (like color overrides).
- [ ] **R-030 — Strict Development Rules, colors**
  > Use the predefined color values inside `lib/utils/brand_colors.dart` (via `context.brand`) or `lib/utils/app_palette.dart` (via `context.palette`). Avoid using raw hardcoded hexadecimal color representations (e.g. `Color(0xFF...)`).
- [ ] **R-031 — UI Implementation Standard, theme extensions**
  > `AppBrandColors`: Accessible via `context.brand`. Houses precise semantic branding tokens.
  >
  > `AppPalette`: Accessible via `context.palette`. Houses the core primitive palette configurations.
- [ ] **R-032 — Strict Development Rules, named routes**
  > Always implement routing using **Named Routes** registered in `lib/utils/routes.dart`.
- [ ] **R-033 — Strict Development Rules, route parameters**
  > If a destination view requires arguments, define a strongly-typed `Params` class inside that destination screen file (e.g. `ProfileScreenParams`).
- [ ] **R-034 — Strict Development Rules, route argument access**
  > Retrieve arguments using the `context.getScreenParamsOf<Params>()` extension method rather than raw `ModalRoute` casting inside views.
- [ ] **R-035 — Feature Building Workflow, route name**
  > Inside `view/<new_feature_name>_screen.dart`, define the static route name string.
- [ ] **R-036 — Component Reuse Protocol, reuse search**
  > Before writing a new UI component, search the `lib/widgets` directory to see if a matching component (e.g., `AppButton`, `CustomTextField`) already exists.
- [ ] **R-037 — Component Reuse Protocol, backwards compatibility**
  > Do not clone or duplicate the file.
  >
  > Extend the functionality of the existing widget.
  >
  > Implement optional configuration parameters inside the constructor with safe default values.
  >
  > Verify that your additions maintain backward compatibility and do not break other screens that consume the same widget.
- [ ] **R-038 — Strict Development Rules, localization**
  > Never use hardcoded String literals in presentation widgets. All copy must be localized using ARB files under `lib/l10n/`.
  >
  > Keys inside `.arb` files must follow `lowerCamelCase` formatting.
  >
  > After modifying an `.arb` file, run `fvm flutter gen-l10n`.
- [ ] **R-039 — Localization Standard, locale parity**
  > Maintain identical key sets across both `app_en.arb` and `app_ja.arb` files to prevent compile-time generation errors.
- [ ] **R-040 — Strict Development Rules, reuse utilities**
  > Do not duplicate core business flows or utilities. Always check `lib/utils/extensions.dart` and `lib/utils/app_build_methods.dart` for helpers first.
- [ ] **R-041 — Strictly Prohibited Anti-Patterns, reusable utilities**
  > Always check `lib/utils/extensions.dart` and `lib/utils/app_build_methods.dart` for reusable extensions (e.g., `.showCircleProgressOnCenter`, `.setProgress`, `.toFormatted`, `showToast`) before writing custom helpers.
- [ ] **R-042 — UI Implementation Standard, progressive loading**
  > Never leave the screen unresponsive while communicating with background APIs.
  >
  > Do **not** use `.showOverlayProgress` on critical state operations. Instead, always use the `.setProgress(this)` extension directly on the API Future inside the consumed ViewModel class.
- [ ] **R-043 — UI Implementation Standard, empty states**
  > Avoid writing manual conditional empty container placeholders.
  >
  > Always use the `.orShowEmptyWidget` extension from `WidgetExtension`.
- [ ] **R-044 — Component Reuse Protocol, pagination**
  > Wrap your `ListView` or `GridView` inside the `.withLoadMore` extension from `lib/utils/extensions.dart`.
- [ ] **R-045 — Lumora Design System, target layout**
  > Designed for a **390 × 844 px** mobile viewport with generous **20px** horizontal page margins, 12px–16px grid gutters, and **28px–36px** vertical section breaks.
- [ ] **R-046 — Lumora Design System, typography**
  > **Cormorant Garamond** brings editorial poise and refined feminine elegance to brand wordmarks, campaign headlines, and section titles. **Inter** handles all functional UI copy, product metadata, prices, and form controls with crisp legibility at mobile sizes.
- [ ] **R-047 — Lumora Design System, content terminology**
  > Use "Bag" (never "Cart"), "Wishlist" (never "Favorites"), and "Discover Your Beauty." as the canonical tagline.
- [ ] **R-048 — Lumora Design System, number formatting**
  > Always use `tabular-nums` for prices, discounts, and ratings (e.g., `$68.00`, `4.9 (128)`).

## Workflow, validation, and anti-patterns

- [ ] **R-049 — AI-Agent Execution Protocol, exploration**
  > Before writing any new code, modifying existing classes, or generating files, the agent **must**:
  > 1. Check the active directory layout and inspect the list of available modules.
  > 2. Read and analyze similar feature implementations in the codebase (e.g., inspect the existing `splashscreen` files or references under `docs/examples/`).
  > 3. Locate existing shared providers, services, models, and utility extensions before assuming a tool is missing.
- [ ] **R-050 — AI-Agent Execution Protocol, permitted modifications**
  > Files under `lib/features/<new_feature>/` (new features).
  >
  > `lib/utils/routes.dart` (registering new screens and view routes).
  >
  > `lib/utils/urls.dart` (adding new API endpoints).
  >
  > `lib/l10n/` (`.arb` files for adding translations).
  >
  > Shared widgets in `lib/widgets/` (only to add backwards-compatible parameters, never to overwrite core logic).
- [ ] **R-051 — Feature Building Workflow, API header initialization**
  > You must chain all required header initializations (e.g. `initLangPrefToHeader()`, `initTokenToHeader()`) sequentially using `.then()` inside the `methodToCall` Future to guarantee headers are set correctly before execution.
- [ ] **R-052 — Known Implementation Patterns, pagination**
  > `fetchListData` automatically increments the page and sets `isAllCompleted`.
- [ ] **R-053 — Strictly Prohibited Anti-Patterns, inline UI text**
  > Rendering UI text labels using inline Strings: `const Text("Submit Form")`.
- [ ] **R-054 — Strictly Prohibited Anti-Patterns, ViewModel constructor coupling**
  > Instantiating or passing `ViewModel` instances inside custom child widget constructor parameters: `MyChildWidget(viewModel: myViewModel)`.
- [ ] **R-055 — Strictly Prohibited Anti-Patterns, base provider**
  > Extending ViewModels from `ChangeNotifier` directly instead of the project's base `ViewModel` class.
- [ ] **R-056 — Strictly Prohibited Anti-Patterns, duplicate utilities**
  > Implementing custom formatters (e.g. currency, date), progress spinners, or dialog popups from scratch.
- [ ] **R-057 — AI-Agent Validation Checklist, commands**
  > Commands run are prefixed with `fvm`.
  >
  > No hardcoded secrets exist in the source code; any new config variables are loaded from the environment/`.env`.
- [ ] **R-058 — AI-Agent Validation Checklist, models**
  > The API response models contain `@JsonSerializable()` mappings.
  >
  > Conflicting code files were cleared and generated using `fvm flutter pub run build_runner build --delete-conflicting-outputs`.
  >
  > The generated `.g.dart` files compile without warnings or errors.
- [ ] **R-059 — AI-Agent Validation Checklist, UI**
  > The view coordinates responsive design sizes using `ScreenUtil`.
  >
  > Font size changes **always** use `.spMin` to ensure legibility on smaller screens.
  >
  > Text widgets consume pre-constructed styles from `lib/utils/styles.dart` instead of writing custom `TextStyle` declarations.
  >
  > Colors are fetched from the theme extension using `context.brand` or `context.palette` instead of using raw hex codes.
  >
  > Async API actions are wrapped in loading visual feedback using the `.showCircleProgressOnCenter<VM>()` or `.setProgress(this)` extensions.
  >
  > Empty state conditions are handled gracefully using the `.orShowEmptyWidget` extension.
- [ ] **R-060 — AI-Agent Validation Checklist, routes**
  > The route name is defined as a static const string inside the screen file.
  >
  > Arguments are encapsulated inside a custom `Params` class.
  >
  > The route is registered in `lib/utils/routes.dart` and supports parameter casting.
  >
  > The screen retrieves its arguments using `context.getScreenParamsOf<Params>()`.
- [ ] **R-061 — AI-Agent Validation Checklist, validation**
  > The project builds and compiles successfully without any Dart analyzer warnings.
  >
  > Checked for duplicate code or methods that could be shared in `lib/utils/extensions.dart`.
- [ ] **R-062 — Removing Mock Data for Production API, final checks**
  > Run verification:
  > - `fvm flutter analyze`
  > - `bash scripts/check_rules.sh`
  > - `fvm flutter test`

## Source inventory reviewed

All files present in `docs/` at planning time were read: the numbered
architecture/development/workflow/API/UI/component/localization/agent/pattern
documents; `lumora_design_system.md`; the example feature's model, generated
model, repo, view, and view model; and the existing reports/checklists
(`COMPLIANCE_REPORT.md`, `DUMMY_IMAGE_AUDIT.md`, `GAP_REPORT.md`,
`REMOVE_MOCK_DATA.md`, `RULES_CHECKLIST.md`, and `TEST_REPORT.md`).

The existing reports contain dated observations and are not represented as
current verified results. The source documents contain unresolved conflicts;
see **Open questions** in `REFACTOR_PLAN.md`.
