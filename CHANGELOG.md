## 2.0.0

* **Breaking**: Raised minimum SDK constraints to Dart `^3.8.0` and Flutter `>=3.32.0`.
* **Breaking**: Renamed `PlatformOS.themeData` to `PlatformOS.theme` and updated it to take theme `data` and platform-specific transform callbacks (`T Function(T data)`) with `T extends Object` type inference — compatible with Material, Cupertino, Fluent UI, macOS UI, Shadcn, and custom design systems.
* **Breaking**: Removed `PlatformOS.targetPlatforms` in favor of `TargetPlatformExtension.pick`.
* Added `fallback` (defaults to `SizedBox.shrink()`), `platform`, and `isWeb` overrides to `PlatformOS`.
* Added `PlatformOS.builder` for lazy platform-specific widget building with `BuildContext`.
* Added `TargetPlatformExtension`: `pick`, `match`, `pickDevice`, `matchDevice`, `isMobile`, `isDesktop`, and `isApple`.
* Re-exported `TargetPlatform`, `defaultTargetPlatform`, and `kIsWeb` from `package:platform_os/platform_os.dart`.
* Removed `package:flutter/material.dart` dependency from the library (now depends only on `widgets.dart` and `foundation.dart`).
* Updated `flutter_lints` to `^6.0.0`, fixed deprecated `headline4` usage in example, and added unit and widget tests.

## 1.0.2
* Code Refactoring.

## 1.0.1
* README File Update.

## 1.0.0
* Describe initial release.
