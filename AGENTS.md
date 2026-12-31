---
description: Rules and conventions for the platform_os Flutter package (architecture, design-system independence, API naming, Dart 3 safety, testing, and CI/release workflow).
---

# `platform_os` Package Rules

## 1. Architecture & Dependency Boundaries
- **SDK Constraints:** `sdk: ^3.8.0`, `flutter: '>=3.32.0'`.
- **Single Public Entrypoint:** Expose only `lib/platform_os.dart`. Keep internal `part` files under `lib/src/` (`lib/src/extension.dart`, `lib/src/private.dart`).
- **Design-System Independence & Web/WASM Safety:**
  - `lib/` must import **only** `package:flutter/foundation.dart` and `package:flutter/widgets.dart`.
  - Never import `dart:io`, `dart:html`, `package:flutter/material.dart`, or `package:flutter/cupertino.dart` inside `lib/`.
  - Re-export `TargetPlatform`, `defaultTargetPlatform`, and `kIsWeb` from `lib/platform_os.dart` so consumers need only a single import.
- **Zero Runtime Third-Party Dependencies:** Keep `dependencies` in root `pubspec.yaml` limited to `flutter` SDK.
- **Example App (`example/`):** Uses `material_ui` and `cupertino_ui` packages (no lint suppressions). Keep unused dependencies removed.

## 2. Public API & Naming Invariants
- **No Duplicate Features:** Every public API must have a distinct role and type signature:
  - `PlatformOS`: declarative `const` widget branching (`fallback = const SizedBox.shrink()`).
  - `PlatformOS.builder`: lazy `WidgetBuilder` (`Widget Function(BuildContext)`) returning a `Builder`.
  - `PlatformOS.theme<T extends Object>`: transforms a shared theme `data` via `T Function(T data)` (must keep `T extends Object` so nullable slots like `MaterialApp.theme` still infer non-nullable `data`).
  - `TargetPlatformExtension`: `pick` / `match` (OS eager/lazy), `pickDevice` / `matchDevice` (device category eager/lazy), `isMobile` / `isDesktop` / `isApple` (web-safe `bool` getters).
- **Avoid Autocomplete Pollution:** Never add public extensions on broad types (`Diagnosticable`, `Widget`, `Object`, `bool?`) or redundant wrappers. Keep helper extensions (`orDefault`, `resolveIsWeb`, `isNative*`) private in `lib/src/private.dart`.
- **Consistent Parameter Naming & Order:**
  - Always name fallback parameters `fallback`, and theme input `data` (never `base`, which collides with Dart's `base` modifier keyword).
  - Order platform parameters consistently: `android`, `iOS`, `fuchsia`, `macOS`, `windows`, `linux`, `web`.
  - Support `platform` and `isWeb` overrides for testing/previews; when `platform != null` and `isWeb == null`, `platform` takes precedence over `kIsWeb`.

## 3. Dart 3 Safety & Documentation
- Use `final class` for `PlatformOS`, `const` constructors, and exhaustive `switch` expressions with **0 `!` null assertions** and **0 `dynamic` return types**.
- Document all public APIs in `lib/` following Effective Dart (`///` comments, concise first-sentence summary, `[identifier]` links, backticks for `` `null` `` / `` `true` `` / `` `false` ``, labelled ```` ```dart ```` examples, no Javadoc `@param`/`@return` tags).

## 4. Verification, Packaging & Git Rules
- **Pre-commit / Pre-release Gates:**
  1. `./scripts/publish.sh` (`--dry-run` default: runs `flutter pub get`, `dart format --output=none --set-exit-if-changed`, `flutter analyze --fatal-infos --fatal-warnings`, package & `example` `flutter test`, and `flutter pub publish --dry-run`).
  2. `./scripts/coverage.sh` — maintain **100% LCOV coverage** on `lib/`.
- **`.pubignore` Hygiene:** Because `.pubignore` replaces `.gitignore` during `pub publish`, always keep `.dart_tool/`, `.github/`, `.packages`, `.widget_preview/`, `**/build/`, `**/coverage/`, `**/doc/api/`, `pubspec.lock`, `scripts/`, and `AGENTS.md` excluded so `flutter pub publish --dry-run` reports **0 warnings** and a minimal archive size.
- **Git & Release Conventions:**
  - Default branch: `master`.
  - Release tags: `v<version>` (or `platform_os-v<version>`), annotated; pushing triggers `.github/workflows/publish.yml` (pub.dev OIDC).
  - Never `git push`, publish to `pub.dev`, or modify remote GitHub resources without explicit user confirmation.
