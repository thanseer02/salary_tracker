# Brand configuration reference

## Contents

- [Status](#status)
- [Identity and layout](#identity-and-layout)
- [Theme](#theme)
- [Assets](#assets)
- [Locale and commerce](#locale-and-commerce)
- [Features, home sections, and services](#features-home-sections-and-services)
- [Validation](#validation)
- [Current brand example](#current-brand-example)
- [Second client example](#second-client-example)

## Status

`BrandConfig` is a Dart class in `lib/configs/brand_config.dart`. `lib/configs/app_configs.dart` loads `brands/<client_id>/brand.json` using the compile-time `BRAND` value (default `lumora`). Native IDs and names are in `brands/clients.json`, not Flutter config. `lib/configs/clients/lumora_config.dart` remains a Lumora fallback for tests.

| Group | Field | Dart type | Required / default | Example | Used by |
|---|---|---|---|---|---|
| Identity | `appName` | `String` | Required | `Lumora` | Material app title; native display name is configured separately |
| Identity | `designWidth` | `int` | Required | `428` | `ScreenUtilInit` design width |
| Identity | `designHeight` | `int` | Required | `926` | `ScreenUtilInit` design height |
| Theme | `fontFamily` | `String` | Required | `OpenSans` | Config field; font isn't registered in pubspec currently |
| Assets | `logoAsset` | `String` | Required | `brands/lumora/assets/logo.svg` | Splash brand centerpiece |
| Assets | `logoDarkAsset` | `String` | Required | `brands/lumora/assets/logo_dark.svg` | Dark-mode splash brand centerpiece |
| Assets | `splashBackgroundAsset` | `String` | Required | `brands/lumora/assets/splash.jpg` | Theme splash background extension |
| Locale | `locale` | `Locale` | Required | `Locale('en', 'US')` | `MaterialApp.supportedLocales`; language provider also has locale state |
| Commerce | `currencyCode` | `String` | Required | `INR` | Brand data for currency formatting |
| Commerce | `currencySymbol` | `String` | Required | `₹` | Current product card price labels |
| Services | `apiBaseUrl` | `String` | Required; empty for samples | `https://api.example.com/` | `UrlHelpers.baseURL` and `baseUrlApi` |
| Services | `firebaseEnabled` | `bool` | Optional; default `false` | `false` | When true, `main()` initializes Firebase |
| Theme | `lightColorScheme` | `ColorScheme` | Required | `ColorScheme(brightness: Brightness.light, ...)` | Theme construction in `lib/utils/themes.dart` |
| Theme | `darkColorScheme` | `ColorScheme` | Required | `ColorScheme(brightness: Brightness.dark, ...)` | Theme construction in `lib/utils/themes.dart` |
| Services | `supportEmail` | `String?` | Optional; default `null` | `help@example.com` | No current consumer confirmed |
| Services | `supportPhone` | `String?` | Optional; default `null` | `+1 555 0100` | No current consumer confirmed |
| Features | `featureFlags` | `Map<String, bool>` | Optional; default `{}` | `{'rewards': false}` | `rewards: false` hides the home rewards banner; other flags are not fully wired to UI yet |
| Home sections | `homeSectionOrder` | `List<String>` | Required | `['hero', 'categories']` | Config value; current section factory/UI is not driven comprehensively by it |

### ColorScheme members

`lightColorScheme` and `darkColorScheme` use Flutter's `ColorScheme` class. Each member below is set explicitly in the current client. The `Color` values are ARGB hexadecimal literals.

| Member | Type | Example (light) |
|---|---|---|
| `brightness` | `Brightness` | `Brightness.light` |
| `primary`, `onPrimary` | `Color` | `0xFF49363C`, `0xFFFFFFFF` |
| `primaryContainer`, `onPrimaryContainer` | `Color` | `0xFF49363C`, `0xFFF7EBEC` |
| `secondary`, `onSecondary` | `Color` | `0xFF7A5860`, `0xFFFFFFFF` |
| `secondaryContainer`, `onSecondaryContainer` | `Color` | `0xFFF2E1E4`, `0xFF49363C` |
| `tertiary`, `onTertiary` | `Color` | `0xFFC58F9B`, `0xFF423137` |
| `tertiaryContainer`, `onTertiaryContainer` | `Color` | `0xFFEAD8D0`, `0xFF49363C` |
| `error`, `onError` | `Color` | `0xFFBA1A1A`, `0xFFFFFFFF` |
| `errorContainer`, `onErrorContainer` | `Color` | `0xFFFFDAD6`, `0xFF93000A` |
| `surface`, `onSurface` | `Color` | `0xFFFCF8F7`, `0xFF49363C` |
| `surfaceContainerLowest` | `Color` | `0xFFFFFFFF` |
| `surfaceContainerLow` | `Color` | `0xFFFCF8F7` |
| `surfaceContainer` | `Color` | `0xFFF2E1E4` |
| `surfaceContainerHigh` | `Color` | `0xFFEAD8D0` |
| `surfaceContainerHighest` | `Color` | `0xFFE3CFC6` |
| `onSurfaceVariant` | `Color` | `0xFF746266` |
| `outline`, `outlineVariant` | `Color` | `0xFF927F83`, `0xFFEDE2E2` |
| `inverseSurface`, `onInverseSurface` | `Color` | `0xFF49363C`, `0xFFFCF8F7` |
| `inversePrimary` | `Color` | `0xFFD4A0AA` |
| `shadow`, `scrim` | `Color` | `0xFF000000`, `0xFF000000` |

The dark color values are listed in the [theme table](#theme).

## Theme

| `ColorScheme` member | Light | Dark |
|---|---:|---:|
| `brightness` | `light` | `dark` |
| `primary` | `#49363C` | `#F7EBEC` |
| `onPrimary` | `#FFFFFF` | `#21191C` |
| `primaryContainer` | `#49363C` | `#493139` |
| `onPrimaryContainer` | `#F7EBEC` | `#F7EBEC` |
| `secondary` | `#7A5860` | `#D4A0AA` |
| `onSecondary` | `#FFFFFF` | `#21191C` |
| `secondaryContainer` | `#F2E1E4` | `#62464D` |
| `onSecondaryContainer` | `#49363C` | `#F7EBEC` |
| `tertiary` | `#C58F9B` | `#D4A0AA` |
| `onTertiary` | `#423137` | `#21191C` |
| `tertiaryContainer` | `#EAD8D0` | `#493139` |
| `onTertiaryContainer` | `#49363C` | `#F7EBEC` |
| `error` | `#BA1A1A` | `#DF8989` |
| `onError` | `#FFFFFF` | `#21191C` |
| `errorContainer` | `#FFDAD6` | `#493139` |
| `onErrorContainer` | `#93000A` | `#F7EBEC` |
| `surface` | `#FCF8F7` | `#2D2226` |
| `onSurface` | `#49363C` | `#F7EBEC` |
| `surfaceContainerLowest` | `#FFFFFF` | `#21191C` |
| `surfaceContainerLow` | `#FCF8F7` | `#2D2226` |
| `surfaceContainer` | `#F2E1E4` | `#2D2226` |
| `surfaceContainerHigh` | `#EAD8D0` | `#493139` |
| `surfaceContainerHighest` | `#E3CFC6` | `#62464D` |
| `onSurfaceVariant` | `#746266` | `#BBA7AA` |
| `outline` | `#927F83` | `#BBA7AA` |
| `outlineVariant` | `#EDE2E2` | `#49383E` |
| `inverseSurface` | `#49363C` | `#F7EBEC` |
| `onInverseSurface` | `#FCF8F7` | `#21191C` |
| `inversePrimary` | `#D4A0AA` | `#49363C` |
| `shadow`, `scrim` | `#000000` | `#000000` |

## Assets

The configured asset fields are only `logoAsset`, `logoDarkAsset`, and `splashBackgroundAsset`. The sample brand files are under `brands/<id>/assets/`. Launcher icons are selected by native flavor settings, not by `BrandConfig`. There is no configured wordmark, onboarding art, or fallback image field.

## Locale and commerce

`locale` is a Flutter `Locale` object; current value is `en_US`. `currencyCode` and `currencySymbol` are strings. The code does not currently provide a `brand.json` locale/currency parser or guarantee all prices use these fields.

## Features, home sections, and services

Current flags are `catalog`, `checkout`, `notifications`, `rewards`, and `wishlist`. Set `featureFlags.rewards` to `false` to hide the rewards banner on the home feed. Other feature flags are not fully wired to UI yet. Current section IDs are `hero`, `categories`, `bestsellers`, `newArrivals`, `exclusiveCollections`, `rewards`, and `recommended`; the list exists in the config, but the UI does not consume it as ordering input. `supportEmail` and `supportPhone` are nullable strings with null defaults.

## Validation

The loader rejects missing/wrongly typed required fields, unsupported color syntax, incomplete color schemes, malformed locale values, or invalid feature flag/list types during startup. Dart's typed casts report malformed optional string values. The flavor checker also verifies config files, configured asset paths, Android resources, iOS scheme/configs and Firebase status. Asset decoding happens when the UI loads each asset. Unknown JSON keys are ignored.

## Current brand example

The complete working JSON example is [brands/lumora/brand.json](../brands/lumora/brand.json); the loader implementation is [lib/configs/app_configs.dart](../lib/configs/app_configs.dart).

## Second client example

The complete sample client example is [brands/lumoraAtelier/brand.json](../brands/lumoraAtelier/brand.json). Native identifiers and display names live in [brands/clients.json](../brands/clients.json).
