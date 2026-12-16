# Home scroll motion investigation

## Step 0: source inspection (no behavior changes made)

### Findings

1. **Lazy build and lifecycle:** the first Home section group is declared with `SliverList.list` in `lib/features/home/widgets/home_feed_tab.dart:153-241`. Repository sections use `SliverList.builder` at `:243-269`, which builds rows as the viewport requests them. Neither list opts out of automatic keep-alives. No Home section state requests keep-alive, so offscreen children can be disposed by the sliver delegate. The `SectionReveal` cache is a process-wide static set (`lib/widgets/section_reveal.dart:24,42-63`), so a disposed section ID is recognized on reconstruction.

2. **Viewport and horizontal animations:** there are no `VisibilityDetector`, `InViewNotifier`, or `flutter_animate` viewport callbacks in Home. `SectionReveal` runs `controller.forward()` in `initState` (`lib/widgets/section_reveal.dart:58-60`); its slide tween has `dx == 0` (`:53-56`) and moves vertically. I found no Home `SlideTransition` with a nonzero horizontal offset outside the hero banner. Home `Transform.translate` calls are vertical: coupon positioning (`lib/features/home/widgets/home_feed_tab.dart:145-147`), search bar (`lib/features/home/widgets/home_search_bar.dart:47`), and hero text (`lib/features/home/widgets/banner_slide.dart:197-198`). Hero image parallax at `banner_slide.dart:128-135` is isolated to the banner.

3. **Section, card, tile, and header animations:** `CategoryTile` still has a delayed per-index **opacity** entrance (`lib/features/home/sections/category_tile.dart:35-53`), with no horizontal translation; press feedback is `AnimatedScale` (`:80-85`). Product card press feedback is also scale-only (`lib/features/home/sections/home_product_card.dart:127`). Home section headers have no slide controller. These may make lazy-built content appear gradually but do not account for a horizontal position change in source.

4. **Images and placeholders:** Home card/tile sections use `CachedNetworkImage` directly, including `category_tile.dart:100-109` and `home_product_card.dart:79`. Those calls do not define a slide transition; image readiness can change opacity/content as scrolling brings uncached images into view. The shared wrapper explicitly configures fade durations in `lib/widgets/app_network_image.dart:34-47`, but it is not used at all of the Home call sites. I found no Home horizontal shimmer sweep.

5. **Carousel settling and item sizing:** Home horizontal rows use `HorizontalSection` (`lib/widgets/horizontal_section.dart:6-29`), whose controller is created once in `initState` (`:32-45`); no initial `animateTo` or `jumpTo` is present. Product carousel card width is computed before list construction (`lib/features/home/sections/product_carousel_section.dart:34-46`). Top-category snap physics uses the computed tile width plus gap (`lib/features/home/sections/top_categories_section.dart:152-168`). The source does not show a first-layout width correction, but runtime settling has not been observed.

6. **Parallax:** the Home feed's header/coupon and search transforms are vertical. Horizontal image parallax is only in the hero banner (`lib/features/home/widgets/banner_slide.dart:128-135`); I found no shared scroll notifier translating Home cards or sections horizontally.

7. **Runtime logging:** source inspection identifies `SectionReveal` forwarding during first construction and delayed category tile fades, but neither reports horizontal movement. I cannot truthfully record which widget fires during a slow physical-device scroll from source inspection alone. No temporary debug logging was added because the next check must establish whether any runtime horizontal motion fires; adding then removing instrumentation without performing that scroll would not provide the requested evidence.

## Runtime confirmation required

The source scan has **not confirmed a horizontal animation firing**, so the investigation stops here as requested. Please provide a short screen recording showing the Home screen while scrolling slowly through the affected sections. Include the device model and approximate scroll speed (for example, a slow finger drag over 2–3 seconds per screen). This will distinguish a horizontal translation from image loading, carousel settling, or the visual impression of the vertical/opacity reveals. After that evidence, I can instrument the specific runtime path, record create/dispose/controller events, and proceed with the targeted fix and tests.

| Widget / path | Candidate trigger | Source finding | Fix | Test result |
|---|---|---|---|---|
| `SectionReveal` | Lazy build / first construction | Controller forwards once per ID; tween is vertical only; static revealed-ID cache survives child disposal | None applied; runtime horizontal movement unconfirmed | Not run; requires confirmation of actual motion first |
| `CategoryTile` | Lazy build / per-index delay | Delayed opacity fade remains; no horizontal tween | None applied; runtime horizontal movement unconfirmed | Not run |
| Home image call sites | Image load | Cached image placeholders/content can fade/change; no source-level slide transition found | None applied; runtime horizontal movement unconfirmed | Not run |
| `HorizontalSection` and snap row | Carousel settling | Controller is created once and item sizes are computed before layout; no programmatic initial scroll found | None applied; runtime settling unconfirmed | Not run |
| Hero banner | Parallax | Banner-only image movement; not applied to Home sections | Existing behavior retained pending recording | Not run |
