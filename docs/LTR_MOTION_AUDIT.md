# Horizontal Motion Audit

## Scan results

Scanned `lib/` for horizontal list and carousel constructors, horizontal `SingleChildScrollView`, translations and slide transitions, scroll controllers and programmatic movement, shimmer/image fades, and page transitions.

| File and line | Section/widget | Classification and cause | Fix/status |
|---|---|---|---|
| `features/home/sections/product_carousel_section.dart:37` | Bestsellers, Picked For You | Horizontal list; no item translation found | Shared `HorizontalSection`; fixed card width in build frame |
| `features/home/sections/category_tiles_section.dart:39` | Trending Categories | Horizontal list; no item translation found | Shared `HorizontalSection` |
| `features/home/sections/top_categories_section.dart:159` | Top Categories | Horizontal list; old per-item stagger was the reported cause | Stagger removed; shared `HorizontalSection` |
| `features/home/sections/new_arrivals_promo_section.dart:39` | Just Dropped / New Arrivals | Horizontal list; no item translation found | Shared `HorizontalSection` |
| `features/home/sections/wishlist_banner_section.dart:32` | From Your Wishlist | Horizontal list; no item translation found | Shared `HorizontalSection` |
| `features/home/sections/brands_to_know_section.dart:35` | Brands To Know | Horizontal list; no item translation found | Shared `HorizontalSection` |
| `features/home/sections/editorial_journal_section.dart:47` | The Journal | Horizontal list; no item translation found | Shared `HorizontalSection` |
| `features/home/sections/limelight_and_arrivals_section.dart:32` | In The Limelight | Horizontal list; no item translation found | Shared `HorizontalSection` |
| `features/home/widgets/home_categories_section.dart:45` | Category circles | Horizontal list; no item translation found | Shared `HorizontalSection` |
| `features/categories/widgets/brands_pane.dart:107` | Featured Brands | Horizontal list; no item translation found | Shared `HorizontalSection` |
| `features/product_detail/widgets/similar_products_section.dart:61` | Similar Products | Horizontal list; no item translation found | Shared `HorizontalSection` |
| `features/notifications/widgets/notifications_filter_bar.dart:36` | Notification filters | Horizontal chip row | Shared `HorizontalSection` |
| `features/home/sections/top_categories_skeleton.dart:17` | Top Categories skeleton | Horizontal skeleton row; static placeholders | Shared `HorizontalSection` |
| `features/home/widgets/immersive_banner.dart:159` | Hero carousel | PageView autoplay | Intentionally left unchanged: hero autoplay/parallax are explicitly retained |
| `features/home/widgets/banner_slide.dart` | Hero image placeholder | Horizontal gradient shimmer sweep | Replaced with shared `AppShimmerPlaceholder`, default pulse from BrandConfig; reduced motion uses a static placeholder |
| `utils/interceptors.dart:937` | Debug inspector | Horizontal debug control | Intentionally left unchanged: developer tool, not app content |
| `features/home/view/home_screen.dart` (previously `PageView`) | Tab roots | Parent tab slide | Replaced with `IndexedStack`; tab state remains mounted |

Other matches: vertical `SingleChildScrollView`s in login, signup, product detail, listing, and games; they are vertical and need no carousel migration.

No separate horizontal sections named offer cards, recently viewed, or product-detail related rows were found by the constructor scan; the similar-products row is listed above. The offer marquee is a deliberate non-section animation.

## Intentionally retained motion

- Hero autoplay and parallax in `banner_slide.dart` and `immersive_banner.dart`.
- Offer marquee, coupon feedback, navigation icon shake, and game animations.

## Results

| Section | Cause found | Fix applied | Test result |
|---|---|---|---|
| HorizontalSection consumers listed above | No per-item horizontal entry motion remained; rows previously lacked common controller ownership | Centralized list implementation, one controller per mounted section, stable IDs for data items | Shared widget LTR tests passed; full per-section lifecycle test coverage remains incomplete |
| Home tab roots | PageView moved tabs horizontally | IndexedStack removes tab movement and retains tab state | Flutter analysis passed; no dedicated transition test |
| Image loading and hero placeholder | Shared AppNetworkImage had default-length image fade; hero placeholder used a horizontal shimmer sweep | Explicit 200ms shared image fade and configurable shared shimmer (default pulse) | Flutter analysis passed |
| SectionReveal | Existing 450ms, 16px vertical reveal | Uses shared AppMotion curve, duration and offset; reduced-motion path shows content immediately | Existing reveal and reduced-motion widget tests passed |

Verification: `fvm flutter test test/features/home/horizontal_section_test.dart test/features/home/ltr_motion_test.dart test/features/home/section_reveal_test.dart` passed (4 tests). `fvm flutter analyze --no-pub` completed with two pre-existing localization deprecation infos. `git diff --check` passed. `bash scripts/check_rules.sh` reports four remaining `Transform.translate` calls in coupon positioning, signup OTP/profile motion, and rewards reveal. The new check intentionally flags these as feature-folder transforms; they are unrelated to horizontal section entry, so their behavior has not been changed. The remaining full per-section looping/navigation/refresh tests have not been implemented.

The new `horizontal_section_scan_test.dart` source scan passed and verifies that raw horizontal scrolling constructors remain centralized (with hero/game/debug allowlists). It is a source scan, not a Home widget-tree scan.

## Changed files

`lib/widgets/horizontal_section.dart`, `lib/widgets/section_reveal.dart`, `lib/widgets/app_network_image.dart`, `lib/widgets/app_shimmer_placeholder.dart`, `lib/configs/brand_config.dart`, `lib/features/home/view/home_screen.dart`, `lib/features/home/widgets/banner_slide.dart`, `lib/features/notifications/widgets/notifications_filter_bar.dart`, `scripts/check_rules.sh`, and the horizontal section migration files listed above.

The existing shared widget test checks first-card x and controller offset over 2 seconds. Automated per-section refresh/navigation/reveal-once and reduced-motion coverage is still needed; the audit does not claim those scenarios passed.
