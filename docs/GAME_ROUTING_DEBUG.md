# Game Routing Debug Report

## Root Cause
1. **Hardcoded route in `payment_screen.dart`**:
   - `lib/features/payment/view/payment_screen.dart:316-317` directly calls:
     ```dart
     GameScreen.routeName,
     arguments: const GameScreenParams(orderId: 'order_latest'),
     ```
     This bypasses any `BrandConfig.gameType` or session-level game selection and always opens `GameScreen` (Glow Match memory game).
2. **No `GameLauncher` / `GameRouteResolver`**:
   - There is no single resolver mapping `PostOrderGameType` (`memory`, `wheel`, `scratch`, `random`, `none`) to its route (`GameScreen.routeName`, `WheelGameScreen.routeName`, `ScratchGameScreen.routeName`).
3. **Default fallback & missing `brand.json` config**:
   - `BrandConfig` defaulted `gameType` to `PostOrderGameType.memory` instead of `PostOrderGameType.none`.
   - `brands/lumora/brand.json` and `brands/lumoraAtelier/brand.json` did not define `game.type` or `game.enabledGames`.
