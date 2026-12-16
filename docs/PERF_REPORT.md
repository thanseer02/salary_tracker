# Lumora performance report

## Summary

Measured 2026-12-11. The report covers the current working tree on Flutter
3.50.0 / Dart 3.14.0. Runtime measurements use the Lumora flavor in **profile**
mode on the attached Samsung SM E156B, Android 16/API 36, 1080×2340, 450 dpi,
90 Hz, Impeller/Vulkan. No iPhone or usable iOS simulator was connected. The
CoreSimulator service failed to initialize, so iOS runtime performance is not
measured.

**Overall verdict: Needs work.** This is a partial audit, not a complete
three-run scenario suite. Across three profile process launches, the Flutter
first-frame proxy was below 2 s; Android launch-to-interactive was not
instrumented, and first rasterized frames took over 2 s. Static review found
several eager data lists and shrink-wrapped grids. Stress scenarios,
scroll/interaction jank, heap retention, request counts, and warm interactive
startup were not measured. Do not use the unavailable measurements as passes.

| Area | Score | Evidence |
|---|---:|---|
| Startup | 2/5 | Median Flutter first frame 953 ms; median first rasterized frame 2,296 ms; skipped-frame bursts logged by Android at launch |
| Scrolling | 2/5 | One historical home raster sample in `PERF_BASELINE.md`; current requested scenarios were not repeated three times |
| Memory | 1/5 | One current normal-start PSS sample; no stress heap snapshots or navigation loop |
| Size | 3/5 | Arm64 release APK 21.5 MB; AAB task failed stripping native symbols; signed IPA unavailable |
| Network | 1/5 | App is mock-backed; no request instrumentation or request-count run |
| Code health | 2/5 | Analyzer reports two deprecation infos; static scan finds unbounded/eager UI list patterns |

No application source was changed for this audit. `scripts/perf_check.sh` is the
only added executable; this report contains the audit results. Existing
workspace modifications from earlier work were left as they were.

## Setup and startup measurements

Versions were read from `fvm flutter --version` and `fvm dart --version`:

- Flutter 3.50.0 stable, framework revision `ab2912035e`, engine
  `371f77202a`.
- Dart 3.14.0 stable, DevTools 2.61.0.
- Flavor `lumora`, `--dart-define=BRAND=lumora`, profile mode.
- `adb` reported physical size 1080×2340, density 450, active refresh rate 90 Hz.
- Profile rendering log reported Impeller/Vulkan.

Three `flutter run --profile --trace-startup` launches were observed on this
device. The first followed a profile APK build/install; the next two followed
`adb shell am force-stop`. These are fresh app processes, not device-reboot or
cleared-data/cache cold boots. Values are Flutter startup trace fields in
milliseconds, not Android intent-to-interactive time.

| Run | Framework init | Flutter first frame | First frame rasterized | Device launch log |
|---:|---:|---:|---:|---|
| 1 | 468.0 | 1,018.2 | 2,414.0 | Android Choreographer logged skipped-frame bursts of 65 and 89 |
| 2 | 333.8 | 952.7 | 2,295.9 | Bursts of 72 and 84 skipped frames |
| 3 | 245.8 | 702.8 | 2,163.8 | Burst of 99 skipped frames |
| **Median** | **333.8** | **952.7** | **2,295.9** | Not a Flutter frame-jank percentage |

The launch budget is under 2 s to the first Flutter frame: **Pass for these
three runs** (worst 1,018.2 ms). The first rasterized-frame median is over 2 s;
this is a separate slower visible-frame signal and is a concern. The native
Choreographer skipped-frame log includes platform launch activity and must not
be reported as dropped Flutter frames.

Android warm interactive startup: **Not measured**. `am start -W` delivered an
intent to an already top-most activity and returned `TotalTime: 0`; that is not
a valid warm-to-interactive measurement. Screen transition time: **Not
measured**.

During a later profile launch for scroll inspection, Android logged an HWUI
`Davey! duration=1444ms` event and Choreographer skipped-frame bursts of 115
and 118 frames. This is platform-window startup evidence, not a Flutter
per-frame raster sample. The phone then presented its lock screen; no scroll
gesture was counted from that session.

One post-launch memory snapshot from `dumpsys meminfo` reported PSS 201,242 KB
and RSS 334,628 KB (normal fixture launch, no stress list loaded). This is a
single settled-process sample, not a peak or leak measurement. Historical
before-change memory and home-scroll frame values are in
[PERF_BASELINE.md](PERF_BASELINE.md); they are not a three-run measurement of
this source revision.

## Scenario results and budgets

The required 3-run interaction protocol could not be completed reliably through
the available UI/device automation, and several screens do not expose the
requested stress counts. “Not measured” is not a pass.

| Scenario (profile mode, Samsung SM E156B) | Build avg/worst | Raster avg/worst | Flutter jank % | Rebuild count | Peak/settled memory | Result |
|---|---|---|---|---|---|---|
| Cold process launch, 3 runs | Not captured per-frame | Not captured per-frame | Not measured | Not measured | 201.2 MB PSS once after launch; peak not measured | First Flutter frame budget passes; rasterized-frame median 2.296 s is over 2 s |
| Warm launch | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured; Activity Manager returned 0 ms for an already-top activity |
| Home slow scroll, top to bottom | Not measured in three current runs | Not measured in three current runs | Not measured | Not measured | Not measured | Not measured; historical six-swipe sample is in baseline |
| Home fast fling, top to bottom | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Home banner autoplay | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Home ticker/marquee | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| App bar color transition while scrolling | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Shop Categories/Brands tab switching | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Shop category switching | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Brands A–Z scroll at 500 brands | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured; stress list was not fully exercised |
| Product list scroll at 200 items | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured; UI does not expose this stress count |
| Product list filter | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Product list sort | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Product list typing/search | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Product detail open from card | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Product gallery swipe | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Reviews scroll | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured; review stress fixture absent |
| Product variant change | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Add to Bag | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Bag scroll and quantity update at 100–200 items | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured; item count not populated |
| Wishlist scroll/toggle at 100–200 items | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured; item count not populated |
| Four-tab switching ×20 | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| Product detail push/pop ×20 | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured; no retained-heap snapshots |
| OTP/login typing | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |
| OTP shake animation | Not measured | Not measured | Not measured | Not measured | Not measured | Not measured |

For historical context only, the pre-change baseline recorded one home scroll
sample at 90 Hz: GPURasterizer draw median 7.99 ms, P95 9.80 ms, max 15.74 ms,
with 6/293 (2.0%) above the 11.111 ms 90 Hz interval. That is a raster-over-
budget proxy, not a complete frame-jank measurement, and it does not meet the
requested three-run current-code comparison.

### Budget checks

| Budget | Result | Evidence |
|---|---|---|
| 95% of frames under 16.6 ms; no scrolling frame over 100 ms | **Not measured** | No current three-run UI-frame stream; historical sample is raster-only |
| Cold launch under 2 s | **Not fully measured** | Flutter first-frame proxy median 952.7 ms, worst 1,018.2 ms; Android launch-to-interactive was not instrumented and rasterized-frame median exceeds 2 s |
| Screen transitions under 300 ms | **Not measured** | No transition timestamps |
| Settled memory under 300 MB with 5,000 products; flat across navigation | **Not measured** | Only normal launch PSS 201.2 MB; stress list and heap-loop not run |
| Home and listing scroll jank under 2% at stress size | **Not measured** | No current stress scroll frame streams |
| Release APK under 25 MB (audit target) | **Pass** | Arm64 release APK 21.5 MB on disk / Flutter APK summary |
| No list image over 300 KB | **Partial pass for local assets only** | Largest checked-in raster asset is 95,409 bytes; remote image payloads were not enumerated |
| No unbounded lists | **Fail** | Findings below: shrink-wrap grids and eager data-built rows |
| No undisposed controllers | **Not confirmed** | Static scan showed dispose paths for sampled owned controllers; no heap/navigation test |
| Zero analyzer warnings | **Pass with infos** | No warning/error severity; two deprecation info diagnostics remain |

## Static review findings

The repeatable source scan is `scripts/perf_check.sh`. Its full line-numbered
match inventory is in [PERF_STATIC_SCAN.md](PERF_STATIC_SCAN.md). It includes
safe matches as well as risks and requires context review. High-impact
candidates found in the current source are listed here with file and line.

### Eager or nested list construction

- **Nested shrink-wrapped grids (all current matches):**
  - [products_list_screen.dart](/Users/tanseer/Projects/lumora_ecommerce_flutter/lib/features/products_list/view/products_list_screen.dart:194) builds a grid inside a `ListView`; filtering and sorting also run in the build path at lines 118–143 and 191–192.
  - [search_screen.dart](/Users/tanseer/Projects/lumora_ecommerce_flutter/lib/features/search/view/search_screen.dart:246) builds a grid inside a list/column scroll path.
  - [wishlist_screen.dart](/Users/tanseer/Projects/lumora_ecommerce_flutter/lib/features/wishlist/view/wishlist_screen.dart:66) builds a grid inside the parent list.
  - [home_products_section.dart](/Users/tanseer/Projects/lumora_ecommerce_flutter/lib/features/home/widgets/home_products_section.dart:82) uses a shrink-wrapped product grid in its scroll section.
- **Data rows constructed eagerly:** [brands_pane.dart](/Users/tanseer/Projects/lumora_ecommerce_flutter/lib/features/categories/widgets/brands_pane.dart:87) uses `ListView(children: ...)`; the brand rows are expanded at line 129. [notifications_screen.dart](/Users/tanseer/Projects/lumora_ecommerce_flutter/lib/features/notifications/view/notifications_screen.dart:91) creates all notification children in a `Column` at lines 93–104. [product_reviews_screen.dart](/Users/tanseer/Projects/lumora_ecommerce_flutter/lib/features/reviews/view/product_reviews_screen.dart:82) expands review rows in the parent `ListView` through line 125.
- **Other scroll/list constructs for context:** vertical `ListView` sites include `add_new_address_screen.dart:97`, `payment_screen.dart:74`, `settings_screen.dart:44`, `checkout_screen.dart:39`, `my_orders_screen.dart:23`, `profile_screen.dart:31`, `edit_profile_screen.dart:58`, `rewards_dashboard_screen.dart:101`, `rewards_history_screen.dart:83`, and `earn_points_screen.dart:48`. These are not all data-driven; individual children were not classified as defects merely because they use `ListView`.
- Category pane now uses `CustomScrollView` / `SliverGrid` at `category_pane.dart:30,73` in this working tree.
- No `itemExtent` or `prototypeItem` was found on the relevant variable-height result lists. Fixed-size use should be assessed per component; a repository-wide automated check would produce false positives for variable-height cards.

### Images and assets

- [extensions.dart](/Users/tanseer/Projects/lumora_ecommerce_flutter/lib/utils/extensions.dart:241) contains direct `Image.network` and bypasses the shared image widget.
- `CachedNetworkImage` call sites not routed through the shared dimension-aware widget occur at `utils/app_build_methods.dart:17`, `features/product/view/product_detail_screen.dart:162`, `features/product_detail/view/product_detail_screen.dart:130`, `features/home/widgets/banner_slide.dart:165`, `features/home/sections/category_tile.dart:107`, `new_arrivals_promo_section.dart:70`, `limelight_and_arrivals_section.dart:53`, `home_product_card.dart:79`, `editorial_journal_section.dart:64`, `category_tiles_section.dart:60`, `trust_service_section.dart:88`, `brands_to_know_section.dart:64`, and `wishlist_banner_section.dart:54`. The two detail gallery calls may intentionally use larger source images; list thumbnails need explicit sizing review.
- Shared [app_network_image.dart](/Users/tanseer/Projects/lumora_ecommerce_flutter/lib/widgets/app_network_image.dart:33) sets `memCacheWidth` / `memCacheHeight` from supplied dimensions. Call sites omitting dimensions still have no decode-size cap.
- Two list/banner precache call sites: `home_app_bar.dart:109` and `top_categories_section.dart:88`. The loaded image count/bytes were not inspected at runtime.
- Largest checked-in raster assets: `assets/images/splash_bg.jpg` 95,409 bytes; `brands/lumora/assets/splash.jpg` 95,409 bytes; `brands/lumoraAtelier/assets/splash.png` 14,585 bytes; `assets/images/error-icon.png` 13,223 bytes; Lumora icon 10,932 bytes; Atelier icon 9,576 bytes. No checked-in raster file exceeds 300 KB. Remote source sizes are unknown.

### Rendering and rebuild patterns

- Glass/compositing effects occur in `widgets/glass_surface.dart:64`, `utils/interceptors.dart:755`, `signup_otp_screen.dart:234`, `home_app_bar.dart:324`, `glass_icon_widget.dart:60`, `location_pill.dart:40`, and `editorial_journal_section.dart:80` (`BackdropFilter`). Most are surfaces/banners, not repeated product cards. No `ShaderMask` or explicit `saveLayer` call was found in Dart sources; the historical VM timeline counted saveLayer events at runtime without attributing each one to a source widget.
- `Opacity`/`AnimatedOpacity` matches: `utils/interceptors.dart:1220`, `utils/extensions.dart:239`, `signup/widgets/otp_input_field.dart:101`, `splashscreen/view/splashscreen.dart:48`, `home_app_bar.dart:366,438`, and `home/widgets/banner_slide.dart:155,226`.
- Repeated `ClipRRect` and shadow matches from `scripts/perf_check.sh` include product/home category and brand image cards, home banner/journal, `glass_surface.dart`, `home_app_bar.dart`, `product_action_bar.dart`, and OTP components. Static matches alone do not establish high GPU cost; the historical saveLayer count is the measured rendering lead.
- `context.watch` whole-provider sites include `main.dart:108,120,124,126`, `product_action_bar.dart:66`, `product_detail_screen.dart:56–57`, `shop_header.dart:17`, `categories_screen.dart:50`, `home_feed_tab.dart:104`, and `top_categories_section.dart:94`. Bag/wishlist provider changes can rebuild consumers that read aggregate provider state. No per-ID build-counter test was run.
- `rg 'setState\\(' lib` found no `setState` calls. This does not prove that provider rebuild scopes are narrow.

### Build work, file size, timers, and disposal

- Filtering/sorting during widget build: `products_list_screen.dart:118–143,191–192`; category filtering/sorting occurs in `category_pane.dart:21–25`; notification filtering is in `notifications_screen.dart:62–68`; brand filtering/sorting is in `categories/view_model/shop_view_model.dart:44–50`. Shop brand search is debounced 250 ms at lines 67–75; product/search typing debounce was not found in the static matches.
- Review display formatting occurs while building rows at `product_reviews_screen.dart:104`; review lists are currently small but would need paging at stress size.
- `AppConfig.loadBrand` synchronously decodes brand JSON at `configs/app_configs.dart:23`; payload size is small in checked-in config, but parse duration was not instrumented. No large JSON parse or disk-read loop was confirmed in the static scan.
- All Dart files over 250 lines found in the scan: `utils/interceptors.dart` (1,651), generated `l10n/app_localizations.dart` (1,621), mock `data/mock/mock_products.dart` (993), generated `l10n/app_localizations_en.dart` (782), mock `data/mock/catalog_dummy_data.dart` (774), `utils/extensions.dart` (756), `features/home/widgets/home_app_bar.dart` (536), `utils/brand_colors.dart` (392), `features/signup/view/signup_otp_screen.dart` (386), `features/home/widgets/banner_slide.dart` (377), `features/checkout/view/checkout_screen.dart` (376), `providers/_base.dart` (369), mock `data/mock/mock_catalog_repository.dart` (359), `features/rewards/view/rewards_dashboard_screen.dart` (356), mock `data/mock/mock_categories.dart` (350), `features/settings/view/settings_screen.dart` (335), `features/payment/view/payment_screen.dart` (314), `data/models/product.dart` (299), mock `data/mock/home_sections_data.dart` (295), `utils/themes.dart` (292), `features/rewards/view/rewards_history_screen.dart` (288), `features/categories/widgets/brands_pane.dart` (284), `features/add_address/view/add_new_address_screen.dart` (276), `features/search/view/search_screen.dart` (274), `features/orders/view/my_orders_screen.dart` (272), `widgets/glass_nav_bar.dart` (267), `features/product/view/product_detail_screen.dart` (267), and `features/home/widgets/immersive_banner.dart` (262). Line count alone is not a performance defect. A separate per-method maximum-build-method-length review was not completed.
- Missing `const` on hot widgets was not comprehensively linted: there is no project lint that defines hot paths or flags those constructors, and doing so from text matches would not be reliable.
- Timers/controllers found in `ShopViewModel`, `OtpViewModel`, `GlassNavBar`, `AppCustomSwitch`, OTP widgets, splash, home banner/category tiles, and product/home sections have source dispose/cancel paths in the inspected code. This static review cannot detect retained references, active off-screen tickers, or image leaks. Heap snapshots before/after 20 navigations were **not measured**.
- No `RepaintBoundary`/off-screen ticker behavior conclusion was made from grep alone; no runtime repaint or ticker profile was collected.

### Data, network, dependencies

- Catalog mock methods accept page/pageSize for some product calls; browse UI is not an infinite-scroll implementation. Most feature repositories return whole lists. See [API_INTEGRATION.md](API_INTEGRATION.md): actual remote endpoint contract remains TBD.
- Repositories are mock-backed. Simulated 400–800 ms delays do not represent HTTP requests. Per-screen repository-call counts, duplicate calls, cache hits, largest JSON payload and parse times were **not measured**. No N+1 remote call can be established without a live API adapter.
- `pubspec.yaml` resolves to 206 package graph nodes and declares 31 non-SDK direct runtime dependencies. A textual import scan produced candidates with no direct `lib/` import: `cupertino_icons`, `json_serializable`, `json_annotation`, `path_provider`, `path`, `permission_handler`, `device_info_plus`, `file_picker`, `image_picker`, `url_launcher`, `package_info_plus`, `firebase_messaging`, `flutter_local_notifications`, `lottie`, and `responsive_framework`. This is a candidate list only: code generation, example docs, plugin registration, and native use need package-by-package verification before removal. No package was removed.

## Release artifact measurements

| Artifact / operation | Result |
|---|---|
| Clean arm64 release APK with `--analyze-size` | Success; APK 21.5 MB; Gradle assemble 157.9 s, shell real time 161.42 s after `flutter clean` |
| APK size-analysis JSON | `/Users/tanseer/.flutter-devtools/apk-code-size-analysis_01.json` |
| Release AAB | Flutter reported failure while stripping native library symbols; a 56 MB `.aab` file exists, but it is not accepted as a verified/uploadable artifact |
| Play delivery/download size | Not measured; no Play Console delivery analysis |
| Unsigned iOS archive | Xcode archive succeeded in 95.3 s; archive 174.7 MB |
| IPA | Not created: `--no-codesign` explicitly skipped IPA export; signing/provisioning not configured for this run |
| Clean release build time | APK clean-state build 161.42 s; includes native Gradle work. The AAB attempt later failed at 120.47 s |

Flutter's APK analyzer reported these largest decompressed entries (the APK
download file itself is compressed):

| Rank | APK entry | Analyzer size |
|---:|---|---:|
| 1 | `lib/arm64-v8a/libflutter.so` (Flutter engine) | 11,080 KiB |
| 2 | `lib/arm64-v8a/libapp.so` (Dart AOT) | 7,681 KiB |
| 3 | `classes.dex` | 778 KiB |
| 4 | Flutter assets | 391 KiB |
| 5 | `resources.arsc` | 246 KiB |
| 6 | Android `res/` | 225 KiB |
| 7 | `classes2.dex` | 79 KiB |
| 8 | `libdatastore_shared_counter.so` | 21 KiB |
| 9 | `META-INF/` | 19 KiB |
| 10 | Kotlin metadata | 12 KiB |

The analyzer also reported tree-shaking of Material Icons from 1,645,184 bytes
to 13,748 bytes and Cupertino Icons from 257,628 bytes to 844 bytes. These are
build outputs, not app-source changes.

## Top 10 bottlenecks by likely user impact

Ranking combines affected screen reach and static construction cost. Except
where a timeline result is called out, these are **source-based candidates**;
no numeric gain is promised.

| Rank | Evidence and cause | Suggested fix | Effort | Expected gain |
|---:|---|---|:---:|---|
| 1 | `products_list_screen.dart:163–205`: nested shrink-wrap grid; repeated full-list filter/sort in widget build | Move to one sliver scroll view, repository paging, memoized/server-side query, debounced search | L | Less work per scroll and interaction as catalog grows |
| 2 | `search_screen.dart:245–257`: nested shrink-wrap results grid | Use a single sliver grid and bounded result pages | M | Fewer offscreen widgets/layout passes |
| 3 | `notifications_screen.dart:91–105`: all rows are expanded in a column | Sliver/list builder with page loading | M | Bounded build/layout work for 1,000 notifications |
| 4 | `product_reviews_screen.dart:82–125`: all reviews are expanded in the screen list | Paginated sliver rows and preformatted review display values | M | Bounded memory and frame work at 20,000 reviews |
| 5 | `brands_pane.dart:87–129`: all brand rows in `ListView(children: ...)`; view model filters/sorts complete list | Lazy A–Z sections/sticky slivers and indexed lookup | M | Bounded row build count at 500 brands |
| 6 | `wishlist_screen.dart:65–75`: nested shrink-wrap grid over all wishlist items | Paged/sliver grid and per-product selectors | M | Reduced layout and provider rebuild work |
| 7 | Image bypasses: `utils/app_build_methods.dart:17`, direct home CNI sites listed above; several omit memory decode bounds | Route list thumbnails through the shared image widget with explicit dimensions and limit precache to visible-nearby items | M | Lower decoded-image memory and less list image work |
| 8 | Historical baseline: 7,178 `Canvas::saveLayer` timeline events across six home swipes; glass/filter and opacity sites include `home_app_bar.dart:324`, `glass_surface.dart:64` | Re-profile each effect; keep blur/clipping only where visually necessary | M | Potential lower raster/compositing cost; source attribution needs DevTools |
| 9 | `CatalogProvider` stores multiple broad lists and consumers watch whole providers (`catalog_providers.dart`, `categories_screen.dart:50`, `home_feed_tab.dart:104`) | Normalize/cache entities by ID and select only the affected ID/item state | L | Fewer unrelated card/screen rebuilds |
| 10 | `main.dart` awaits brand config/Firebase before `runApp`; first rasterized frame median 2.296 s | Defer noncritical initialization after first frame where feature requirements permit; profile each startup phase | M | Earlier visible first frame; effect needs repeated phase timing |

## Prioritized fixes

1. Replace nested shrink-wrap result grids with sliver layouts.
2. Add a shared `Page<T>` contract and infinite-scroll/error/retry/refresh flow
   to mock and API repositories after backend paging details are confirmed.
3. Convert brand, notification, review, wishlist, and order data rows to lazy
   builders; add stable IDs and narrow provider selection.
4. Run the requested scenarios three times on stress fixtures, collecting UI
   and raster frame timings plus memory before/peak/after.
5. Add heap snapshots and decoded-image/cache counters around repeated
   navigation; verify disposal and ticker behavior dynamically.
6. Confirm which no-import dependency candidates are genuinely unused, then
   remove only with tests and native plugin verification.
7. Resolve the Android native-symbol stripping failure; configure signing and
   distribution export before reporting AAB/IPA delivery sizes.

## Commands and repeatability

Static checks, Flutter/Dart versions, device enumeration, analyzer output, and
asset inventory:

```bash
scripts/perf_check.sh
```

Include release APK size analysis and AAB build attempts:

```bash
PERF_BUILD=1 scripts/perf_check.sh
```

Three profile startup traces used:

```bash
fvm flutter run --profile --flavor lumora --dart-define=BRAND=lumora --trace-startup -d RZCX90B514F
adb shell am force-stop com.lumora.ecommerce
fvm flutter run --profile --flavor lumora --dart-define=BRAND=lumora --trace-startup -d RZCX90B514F
adb shell am force-stop com.lumora.ecommerce
fvm flutter run --profile --flavor lumora --dart-define=BRAND=lumora --trace-startup -d RZCX90B514F
```

For an attempted stress launch (the existing stress fixtures only expand
products, brands and categories; this does not populate review/order/bag lists):

```bash
fvm flutter run --profile --flavor lumora --dart-define=BRAND=lumora --dart-define=PERF_STRESS=true --trace-startup -d RZCX90B514F
```

Artifact commands and outcomes:

```bash
fvm flutter clean
fvm flutter build apk --release --flavor lumora --dart-define=BRAND=lumora --target-platform android-arm64 --analyze-size
fvm flutter build appbundle --release --flavor lumora --dart-define=BRAND=lumora
fvm flutter build ipa --release --flavor lumora --dart-define=BRAND=lumora --no-codesign
```

`flutter clean` removes generated/ignored artifacts. The release APK command
completed. The AAB command reported native-symbol stripping failure, and the
unsigned iOS command produced an archive while skipping IPA export. The Android
toolchain also reports missing command-line tools and unknown license status in
`fvm flutter doctor -v`.

For a proper frame run, use the Flutter VM timeline/DevTools on the live profile
process, repeat each physical gesture identically three times, and record the
device refresh rate. For leak checks, record the DevTools heap and image-cache
state before navigation, after each 20-cycle sequence, and after GC; do not
infer retention from one Android PSS snapshot. The required navigation, stress
list, request-count, cache-hit, real iPhone, and warm-launch runs remain **Not
measured** in this report.
