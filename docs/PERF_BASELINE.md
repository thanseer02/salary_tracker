# Performance baseline

## Measurement status

This document records the unmodified app before optimization. Measurements were
captured on 2026-12-11 in Flutter profile mode on a connected Samsung SM E156B
(Android 16, API 36, 1080×2340, 450 dpi). Rendering used Impeller/Vulkan. The
profile flavor was `lumora`, launched with
`--dart-define=BRAND=lumora`. Flutter was pinned through FVM.

The repository currently has small mock datasets, not the requested stress
datasets. Per the instruction to record a baseline before code changes, no
stress-data generator or performance instrumentation has been added yet. The
large-data scenarios below are explicitly marked unmeasured; their numbers
must not be inferred from the small fixtures.

## Startup and memory

The startup trace was produced with `fvm flutter run --profile --trace-startup`
and saved to `build/start_up_info.json`.

| Metric | Observed value |
|---|---:|
| Flutter framework initialization | 412.5 ms |
| First frame | 555.1 ms |
| First frame rasterized | 1,089.4 ms |
| Time after framework initialization to first frame | 142.6 ms |
| App PSS before home scrolling | 323.0 MB |
| App RSS before home scrolling | 457.0 MB |
| App PSS after six home-feed swipes | 475.5 MB |
| App RSS after six home-feed swipes | 619.3 MB |

Memory rose by about 152.5 MB PSS during the home-feed scroll sample. This is
one before/after observation in a single process, not a repeated-navigation
memory test. The screenshot-heavy feed and image cache are likely contributors;
the test did not separately attribute allocations.

## Home-feed scroll frame sample

Six vertical swipe gestures were issued in profile mode after clearing the
Flutter VM timeline. The phone reported a frame interval of 11.111 ms (90 Hz).
Flutter VM events were summarized from the UI and raster threads.

| Measure | UI build | Layout | Paint | GPU raster draw |
|---|---:|---:|---:|---:|
| Samples | 615 | 295 | 295 | 293 |
| Median | 0.25 ms | 1.38 ms | 0.90 ms | 7.99 ms |
| P90 | 1.51 ms | 1.99 ms | 1.16 ms | 9.07 ms |
| P95 | 1.69 ms | 2.74 ms | 1.32 ms | 9.80 ms |
| Maximum | 4.18 ms | 4.60 ms | 1.79 ms | 15.74 ms |

Six of 293 GPU-raster draw samples exceeded the device's 11.111 ms frame
interval (2.0%). Treat this as a raster-over-budget proxy, not a complete app
jank percentage: Android `dumpsys gfxinfo` sees the host `SurfaceView` rather
than Flutter's individual frames on this device. The VM's `SceneDisplayLag`
events each reported one vsync transition, so that field was not used as a
dropped-frame percentage. The Android graphics counter only reported three
frames for the app and is not representative of the Flutter frame stream.

The VM timeline recorded 7,178 `Canvas::saveLayer` events during this scroll
sample. The timeline count identifies a rendering cost worth investigating;
it does not by itself identify which widget caused each layer.

## Dataset sizes and scenario coverage

The current fixture counts below were read from the checked-in mock sources.
They are not stress-test counts.

| Domain | Current fixture size | Requested stress size | Baseline status |
|---|---:|---:|---|
| Catalog products (`catalogProductsData`) | 40 | 5,000 | Not profiled at stress size |
| Legacy mock products | 61 | 5,000 | Not profiled at stress size |
| Catalog brands | 15 | 500 | Not profiled at stress size |
| Legacy mock brands | 12 | 500 | Not profiled at stress size |
| Catalog categories | 10 | 300 | Not profiled at stress size |
| Legacy mock categories | 39 | 300 | Not profiled at stress size |
| Product detail reviews | 3 | 20,000 | Not profiled at stress size |
| Notifications | 5 | 1,000 | Not profiled at stress size |
| Checkout bag rows | 2 sample rows | 200 | Not profiled at stress size |
| Provider bag state | 0 initially | 200 | Not profiled at stress size |
| Orders | No large mock order list located | 2,000 | Not measured |

Only the home-feed scroll has a separately isolated frame sample. Product
listing, product search/filter/sort, detail/reviews, wishlist, 200-item bag,
brand A–Z, and notifications have no reliable per-scenario frame measurements
yet. Startup's brand JSON parse duration was not instrumented separately.
Those measurements are required before a before/after comparison can be
claimed.

## Initial bottleneck candidates

These are source observations to guide the next profiling pass, not a ranked
claim that each was measured as a top-10 runtime hotspot.

1. The home feed combines large image banners, carousels, and a glass navigation
   surface. The observed `Canvas::saveLayer` count makes compositing and image
   work the first areas to inspect.
2. `main()` waits for brand configuration and optional Firebase initialization
   before `runApp()`.
3. `MyApp` creates feature providers eagerly; the home screen starts catalog
   loading for categories, brands, featured brands, and several product groups.
4. `CatalogProvider` keeps multiple complete lists in provider state and emits
   provider-wide notifications.
5. `getBrowseProducts()` maps all active catalog DTOs into products before
   applying query and scope filtering, then sorts and materializes the result.
6. `ProductsListScreen` retrieves a complete result and performs filtering and
   sorting in its view; its grid is shrink-wrapped inside an outer `ListView`.
7. `CategoryPane` filters/sorts category data during build and uses a
   shrink-wrapped grid inside another scrollable.
8. `BrandsPane` constructs rows for all brands in a `ListView(children: ...)`
   instead of building visible rows lazily.
9. Notifications and product reviews place every current row into a `Column`
   within a parent list; this will not scale to the requested record counts.
10. `AppNetworkImage` uses cached network images, but the current list-image
    call sites do not provide display-sized decode dimensions or a measured
    image-cache budget.

Additional risks to measure include sorting and string normalization in build
paths, home precaching, repeated full-list copies in state updates, and retained
image/controller memory across navigation.

## Reproduction

Use the same flavor and device, and do not compare debug-mode results with this
profile baseline:

```bash
fvm flutter run --profile --flavor lumora --dart-define=BRAND=lumora --trace-startup -d <device-id>
```

For the home scroll sample, clear the VM timeline, issue six consistent
vertical swipes through the home feed, then summarize `BUILD`, `LAYOUT`,
`PAINT`, and `GPURasterizer::Draw` durations from the Flutter VM timeline. Record
Android PSS/RSS before and after the same scroll. Re-run each scenario several
times after a stress-data generator exists and report medians and tail
percentiles. Do not treat the three-frame `gfxinfo` SurfaceView count as the
Flutter jank denominator.
