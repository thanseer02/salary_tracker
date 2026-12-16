# Home reverse-scroll motion investigation

## Step 0: source inspection (no behavior changes made)

### Findings

1. **Disposal and rebuild:** repository-fed rows are provided by `SliverList.builder` in `lib/features/home/widgets/home_feed_tab.dart:243-269`; no explicit `cacheExtent`, `addAutomaticKeepAlives`, or keep-alive mixin appears in the Home feed/section folders. Sliver children may therefore be disposed outside the sliver's cache area and rebuilt when scrolling back. The static section group uses `SliverList.list` at `home_feed_tab.dart:153-241`.

2. **Reveal state:** `SectionReveal` does not store the revealed flag in an individual State. It uses static `SectionReveal._revealedIds` (`lib/widgets/section_reveal.dart:21-24`) and checks/inserts the ID during `initState` (`:40-63`). That survives section disposal/rebuild and tab switches for the process lifetime, though it is not owned by `HomeViewModel` and is not tied to refresh/session lifecycle. A previously revealed section sets the controller to 1.0 and does not call `forward()` again. The vertical reveal tween has `dx == 0` (`:53-56`).

3. **Direction-driven code:** `HomeScreen._onScrollNotification` handles vertical `ScrollUpdateNotification` deltas and updates only `_isNavCompact` (`lib/features/home/view/home_screen.dart:58-71`). It does not pass direction or offset to sections/cards. Home's coupon transform is vertical (`lib/features/home/widgets/home_feed_tab.dart:145-147`); hero parallax is limited to `banner_slide.dart:128-135`.

4. **Viewport triggers:** no `VisibilityDetector`, `InViewNotifier`, or `flutter_animate` `onVisible` usage appears in Home. Section reveal starts from `initState`; the static ID set prevents replay for an ID after reconstruction.

5. **Carousel restore and settling:** each `HorizontalSection` creates a new plain `ScrollController` in `initState` and disposes it with the widget (`lib/widgets/horizontal_section.dart:32-45`). It does not save/restore an offset, set an initial offset, or animate/jump on build (`:47-65`). Thus if a section was horizontally scrolled and then disposed, reconstruction starts at offset zero. That is a possible horizontal position reset after rebuild, but this source does not show it animating or being triggered by vertical scroll direction. Only top categories supply snap physics, using `tileWidth + gap` (`lib/features/home/sections/top_categories_section.dart:152-168`); the physics settles after a horizontal drag/ballistic scroll, not when the vertical feed moves.

6. **Layout and placeholders:** product card widths are calculated before list construction (`lib/features/home/sections/product_carousel_section.dart:34-46`); category cards reserve image space with a 4:5 `AspectRatio` (`lib/features/home/sections/category_tile.dart:93-109`). Other Home sections also provide fixed row heights around their horizontal lists. `CategoryTile` has an index-delayed opacity animation in `category_tile.dart:35-49`, which can run again if that tile is reconstructed; it does not translate horizontally. Home image calls use `CachedNetworkImage`; image loading can change visible content/opacity but no horizontal sweep/slide is evident in those call sites.

7. **Parallax / horizontal transforms:** search under `lib/features/home` finds no vertical-scroll-linked horizontal transform in section/card code. `banner_slide.dart:128-135` is the only horizontal image parallax located and belongs to the hero banner. The bottom nav's `Offset(pos * itemWidth, 0)` in `lib/widgets/glass_nav_bar.dart:147-148` animates its own indicator, not Home sections.

8. **Runtime logging:** static inspection found no Home section animation with a nonzero horizontal Offset and no direction-driven section animation. Flutter could not be launched in this environment because the FVM SDK attempted to write engine cache files outside the writable workspace and was denied. Therefore I did not add temporary logs that could not be exercised, and cannot report a widget firing horizontal motion while scrolling up.

## Runtime confirmation required

The requested stop condition applies: no horizontal animation firing on reverse scroll has been confirmed. Please provide a short recording that scrolls down three screens, up three screens, then down again, including the device model and approximate scroll speed. This will show whether the movement is an actual horizontal translation, a carousel offset reset, image loading, or another visual effect. No behavior code has been changed pending that evidence.

| Widget / path | Candidate trigger | Source finding | Fix | Test result |
|---|---|---|---|---|
| `SectionReveal` | Disposal and rebuild | Revealed IDs are held in a static set; repeat forward is suppressed. Tween is vertical-only. | None; reverse-scroll horizontal motion unconfirmed | Not run; requires runtime confirmation |
| `CategoryTile` | Disposal and rebuild | Per-index delayed fade can restart; no horizontal movement in its animation. | None; runtime motion unconfirmed | Not run |
| `HorizontalSection` | Carousel restore | New controller starts without saved offset after disposal; source has no animated restore. | None; need to confirm whether a reset matches the reported motion | Not run |
| Home vertical scroll listener | Direction | Changes bottom-nav compactness only; does not feed section/card transforms. | None | Not run |
| Hero banner | Parallax | Horizontal image parallax is banner-local. | Existing banner behavior retained | Not run |
