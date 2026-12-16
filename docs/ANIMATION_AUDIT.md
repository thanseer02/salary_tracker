# Home Screen Animation Audit

## Findings (`lib/features/home/`)
- `lib/features/home/view/home_screen.dart:48`: `_pageController.animateToPage(...)` — tab switching between top-level pages (expected).
- `lib/features/home/widgets/banner_slide.dart:128,196,276`: `Transform.translate` / `SlideTransition` — hero banner parallax and text entry (banner-internal, kept).
- `lib/features/home/widgets/home_feed_tab.dart:144`: `Transform.translate` — collapsing header / scroll-linked offset.
- `lib/features/home/widgets/immersive_banner.dart:101`: `_pageController.animateToPage(...)` — hero carousel autoplay (kept).
- `lib/features/home/widgets/home_app_bar.dart:180`: `TweenAnimationBuilder<Color?>` — app bar color transition on scroll (kept).
- `lib/features/home/sections/category_tile.dart`: Previously had `SlideTransition` + `FadeTransition` with staggered `Future.delayed(50ms * index)` per item, causing uneven/horizontal-feeling entry.

## Root Cause
- Individual sections and tiles either had no unified reveal or used per-item staggered animations (`CategoryTile`), while other sections rendered immediately without a shared `SectionReveal` wrapper.

## Resolution
- Introduce a single `SectionReveal` widget (`lib/widgets/section_reveal.dart`) driven by `BrandConfig.motionConfig` (`450ms`, `Curves.easeOutCubic`, `Offset(0, 0.04)`, `60ms` stagger up to 4 sections, plays once per `sectionId`, zero horizontal offset).
