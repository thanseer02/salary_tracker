# Left-to-Right Motion Debug Report

## Bisect & Inspection Findings
1. **Shimmer**: No horizontal sweep shimmer widget is used in `lib/features/home/sections/` or `lib/widgets/`.
2. **Image fade-in**: `CachedNetworkImage` uses default fade-in (`500ms`), no horizontal translation.
3. **Section animation**: `SectionReveal` (`lib/widgets/section_reveal.dart`) uses `FadeTransition` + `SlideTransition(Offset(0, 0.04) -> Offset.zero)` with `dx == 0.0`.
4. **Scroll position**: `TopCategoriesSection` (`lib/features/home/sections/top_categories_section.dart`) uses `CategorySnapScrollPhysics` where `position.pixels == 0.0` yields `target == 0.0` (no initial snap). No `ScrollController` is created in `build`, and no `animateTo`/`jumpTo` runs in `initState` or `addPostFrameCallback`.
5. **Item-level animation**: `CategoryTile` (`lib/features/home/sections/category_tile.dart`) previously had a per-item `SlideTransition` + staggered `Future.delayed`, which was removed.
6. **Parent**: `HomeScreen` uses `PageView` for top-level bottom-nav tab switching (`Home`, `Categories`, `Profile`, `Bag`), which slides horizontally only when switching tabs.

## Verification
- `test/features/home/ltr_motion_test.dart` pumps `SectionReveal` + horizontal `ListView` for 2 seconds in `16ms` steps and asserts:
  - First card's left-edge `dx` remains constant.
  - `ScrollController.offset` remains `0.0`.
- `scripts/check_rules.sh` enforces no `ScrollController`/`PageController` instantiation in `build` and no `animateTo`/`jumpTo` in `initState`/`addPostFrameCallback` in `lib/features/home/`.
