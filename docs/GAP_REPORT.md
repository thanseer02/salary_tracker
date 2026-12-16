# LUMORA Gap Report

| Rule ID | Current State | Required State | Files Affected | Planned Change |
|---|---|---|---|---|
| R-003 | 6 `setState` calls in `lib/` | Never use `setState`; use `ValueNotifier` + `ValueListenableBuilder` | See `grep -rn "setState" lib/` | Replace `setState` with `ValueNotifier` |
| R-004 | 187 `Color(0x...)` and 52 `Colors.*` in `lib/` | Use `Theme.of(context).colorScheme` | Theme/utils + legacy widgets | Keep palette in `lib/utils/`, migrate widgets to `colorScheme` |
| R-009 | Inline `unsplash.com` URLs in `home_sections_data.dart` and `hero_banner_data.dart` | All mock image URLs in `lib/data/mock/mock_images.dart` | `home_sections_data.dart`, `hero_banner_data.dart` | Replace inline URLs with `MockImages` |
| R-002 | `.spMin` used in all new/updated widgets | `.spMin` only | `lib/features/home/sections/`, `lib/features/product/` | Compliant |
| R-008 | `lib/data/` centralized + feature `data/` & `widgets/` | Feature `data/` & `widgets/` + centralized `lib/data/` | `lib/data/`, `lib/features/` | Compliant |
