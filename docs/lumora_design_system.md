---
name: "LUMORA"
description: "Luxury minimalist editorial beauty and cosmetics e-commerce design system in warm ivory, dusty rose, warm beige, deep plum, and charcoal."
---

## Overview

LUMORA is a luxury cosmetics and skincare shopping experience designed with an editorial beauty-brand aesthetic. Generous whitespace, refined serif-and-sans typography, high-key studio product photography, and quiet tonal layering let each formula and campaign image breathe without visual clutter.

The system balances warmth and restraint: warm ivory and beige grounds in light mode transition seamlessly to warm charcoal (`#171416`) and subtle plum-charcoal (`#211B1E` / `#292126`) surfaces in dark mode, preserving high legibility and an understated sense of prestige across every touchpoint.

## Colors

The Modern Feminine Luxury palette pairs **Deep Mauve Charcoal** (`#49363C`) and **Dusty Rose** (`#C58F9B` / `#D4A0AA`) with **Blush Ivory** (`#FCF8F7`), **Soft Rose** (`#F2E1E4` / `#493139`), and **Warm Nude** (`#EAD8D0` / `#62464D`). Mode-specific semantic roles ensure WCAG AA contrast across both light and dark themes.

- **Primary:** Deep mauve charcoal (`#49363C`) anchors primary actions and typography in light mode, shifting to luminous rose-ivory (`#F7EBEC`) in dark mode.
- **Secondary & Accent:** Dusty rose (`#C58F9B` / `#D4A0AA`) and soft rose (`#F2E1E4` / `#493139`) create quiet feminine warmth, balanced by warm nude (`#EAD8D0` / `#62464D`) containers.
- **Surfaces & Borders:** Blush-ivory (`#FCF8F7`) and crisp white (`#FFFFFF`) with `#EDE2E2` borders in light mode; deep plum-cocoa (`#21191C`, `#2D2226`) with `#49383E` borders in dark mode.

```yaml
colors:
  dusty-rose: "#C58F9B"
  ivory: "#FCF8F7"
  warm-beige: "#EAD8D0"
  deep-plum: "#49363C"
  charcoal: "#49363C"
  light:
    primary: "#49363C"
    on-primary: "#FFFFFF"
    primary-container: "#49363C"
    on-primary-container: "#F7EBEC"
    secondary: "#7A5860"
    on-secondary: "#FFFFFF"
    secondary-container: "#F2E1E4"
    on-secondary-container: "#49363C"
    tertiary: "#C58F9B"
    on-tertiary: "#423137"
    tertiary-container: "#EAD8D0"
    on-tertiary-container: "#49363C"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FCF8F7"
    on-background: "#49363C"
    surface: "#FCF8F7"
    surface-dim: "#EDE2E2"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#FCF8F7"
    surface-container: "#F2E1E4"
    surface-container-high: "#EAD8D0"
    surface-container-highest: "#E3CFC6"
    on-surface: "#49363C"
    surface-variant: "#F2E1E4"
    on-surface-variant: "#746266"
    outline: "#927F83"
    outline-variant: "#EDE2E2"
    inverse-surface: "#49363C"
    inverse-on-surface: "#FCF8F7"
    inverse-primary: "#D4A0AA"
    shadow: "#000000"
    scrim: "#000000"
  dark:
    primary: "#F7EBEC"
    on-primary: "#21191C"
    primary-container: "#493139"
    on-primary-container: "#F7EBEC"
    secondary: "#D4A0AA"
    on-secondary: "#21191C"
    secondary-container: "#62464D"
    on-secondary-container: "#F7EBEC"
    tertiary: "#D4A0AA"
    on-tertiary: "#21191C"
    tertiary-container: "#493139"
    on-tertiary-container: "#F7EBEC"
    success: "#8FAE91"
    on-success: "#21191C"
    error: "#DF8989"
    on-error: "#21191C"
    error-container: "#493139"
    on-error-container: "#F7EBEC"
    background: "#21191C"
    on-background: "#F7EBEC"
    surface: "#2D2226"
    surface-dim: "#21191C"
    surface-bright: "#493139"
    surface-container-lowest: "#21191C"
    surface-container-low: "#2D2226"
    surface-container: "#2D2226"
    surface-container-high: "#493139"
    surface-container-highest: "#62464D"
    on-surface: "#F7EBEC"
    surface-variant: "#493139"
    on-surface-variant: "#BBA7AA"
    outline: "#BBA7AA"
    outline-variant: "#49383E"
    inverse-surface: "#F7EBEC"
    inverse-on-surface: "#21191C"
    inverse-primary: "#49363C"
    shadow: "#000000"
    scrim: "#000000"
```

## Typography

**Cormorant Garamond** brings editorial poise and refined feminine elegance to brand wordmarks, campaign headlines, and section titles. **Inter** handles all functional UI copy, product metadata, prices, and form controls with crisp legibility at mobile sizes.

```yaml
typography:
  display-lg:
    fontFamily: "Cormorant Garamond"
    fontSize: 44px
    fontWeight: 500
    lineHeight: 48px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Cormorant Garamond"
    fontSize: 32px
    fontWeight: 500
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Cormorant Garamond"
    fontSize: 36px
    fontWeight: 600
    lineHeight: 42px
    letterSpacing: -0.25px
  headline-lg-mobile:
    fontFamily: "Cormorant Garamond"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 34px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Cormorant Garamond"
    fontSize: 24px
    fontWeight: 600
    lineHeight: 30px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Cormorant Garamond"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Inter"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0.2px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.4px
  label-sm:
    fontFamily: "Inter"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.5px
```

## Layout & Spacing

Designed for a **390 × 844 px** mobile viewport with generous **20px** horizontal page margins, 12px–16px grid gutters, and **28px–36px** vertical section breaks. All spacing tokens are built on a strict **4px** base unit.

```yaml
spacing:
  space-1: 4px
  space-2: 8px
  space-3: 12px
  space-4: 16px
  space-5: 20px
  space-6: 24px
  space-8: 32px
  space-10: 40px
  space-12: 48px
```

## Elevation & Depth

Hierarchy is established primarily through **tonal surface layering** (`surface` → `surface-container-low` → `surface-container`) and generous whitespace rather than heavy drop shadows. Hairline `outline-variant` borders (1px) define form fields and subtle card edges without visual noise.

## Shapes

Soft, architectural radii balance organic beauty warmth with clean editorial geometry. Inputs and product cards use `12px` (`md`), feature banners use `16px` (`lg`), and pills/avatars/badges use `9999px` (`full`).

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion is unhurried, tactile, and restrained. Interactive state transitions respond within `150ms`, while screen transitions and drawers decelerate smoothly over `280ms`. Only `transform`, `opacity`, and color properties are animated.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 280ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Refined, warm, and assured — editorial beauty copy without hype or exclamation marks.
- **Capitalisation:** Sentence case for body copy and inputs; Title Case for product names, categories, and section headers; tracked uppercase (`LUMORA`) for the brand wordmark.
- **Terminology:** Use "Bag" (never "Cart"), "Wishlist" (never "Favorites"), and "Discover Your Beauty." as the canonical tagline.
- **Action labels:** Clear, concise verb phrases (`Shop Now`, `Add to Bag`, `Create Account`, `Sign In`).
- **Numbers & pricing:** Always use `tabular-nums` for prices, discounts, and ratings (e.g., `$68.00`, `4.9 (128)`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
