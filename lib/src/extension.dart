part of '../platform_os.dart';

/// Platform branching and classification helpers on [TargetPlatform].
extension TargetPlatformExtension on TargetPlatform {
  /// Whether this platform is a native mobile OS ([TargetPlatform.android] or
  /// [TargetPlatform.iOS]).
  ///
  /// Always `false` when [kIsWeb] is `true`.
  bool get isMobile => !kIsWeb && isNativeMobile;

  /// Whether this platform is a native desktop OS ([TargetPlatform.macOS],
  /// [TargetPlatform.windows], or [TargetPlatform.linux]).
  ///
  /// Always `false` when [kIsWeb] is `true`.
  bool get isDesktop => !kIsWeb && isNativeDesktop;

  /// Whether this platform is a native Apple OS ([TargetPlatform.iOS] or
  /// [TargetPlatform.macOS]).
  ///
  /// Always `false` when [kIsWeb] is `true`.
  bool get isApple => !kIsWeb && isNativeApple;

  /// Returns the value matching this platform, or [fallback] if not specified.
  ///
  /// When [isWeb] is `true` (defaults to [kIsWeb]), [web] is returned if
  /// non-`null`, otherwise [fallback]. Pass [isWeb] to override web detection
  /// in tests or previews.
  ///
  /// ```dart
  /// final padding = defaultTargetPlatform.pick(
  ///   16.0,
  ///   iOS: 20.0,
  ///   web: 24.0,
  /// );
  /// ```
  T pick<T>(
    T fallback, {
    T? android,
    T? iOS,
    T? fuchsia,
    T? macOS,
    T? windows,
    T? linux,
    T? web,
    bool isWeb = kIsWeb,
  }) {
    if (isWeb) return web ?? fallback;

    return switch (this) {
          TargetPlatform.android => android,
          TargetPlatform.fuchsia => fuchsia,
          TargetPlatform.iOS => iOS,
          TargetPlatform.linux => linux,
          TargetPlatform.macOS => macOS,
          TargetPlatform.windows => windows,
        } ??
        fallback;
  }

  /// Invokes and returns the result of the callback matching this platform.
  ///
  /// Only the matching callback is executed. If no callback is provided for
  /// the active platform, [fallback] is invoked. Pass [isWeb] to override
  /// [kIsWeb] in tests or previews.
  ///
  /// ```dart
  /// final label = defaultTargetPlatform.match(
  ///   () => 'Other',
  ///   android: () => 'Android',
  ///   iOS: () => 'iOS',
  ///   web: () => 'Web',
  /// );
  /// ```
  T match<T>(
    T Function() fallback, {
    T Function()? android,
    T Function()? iOS,
    T Function()? fuchsia,
    T Function()? macOS,
    T Function()? windows,
    T Function()? linux,
    T Function()? web,
    bool isWeb = kIsWeb,
  }) {
    return pick<T Function()>(
      fallback,
      android: android,
      iOS: iOS,
      fuchsia: fuchsia,
      macOS: macOS,
      windows: windows,
      linux: linux,
      web: web,
      isWeb: isWeb,
    )();
  }

  /// Returns the value matching the device category, or [fallback] if omitted.
  ///
  /// Evaluates [web] when [isWeb] is `true`, [mobile] for Android and iOS,
  /// [desktop] for macOS, Windows, and Linux, and [fallback] otherwise
  /// (including [TargetPlatform.fuchsia]).
  ///
  /// ```dart
  /// final columns = defaultTargetPlatform.pickDevice(
  ///   1,
  ///   mobile: 1,
  ///   desktop: 3,
  ///   web: 2,
  /// );
  /// ```
  T pickDevice<T>(
    T fallback, {
    T? mobile,
    T? desktop,
    T? web,
    bool isWeb = kIsWeb,
  }) {
    if (isWeb) return web ?? fallback;
    if (isNativeMobile) return mobile ?? fallback;
    if (isNativeDesktop) return desktop ?? fallback;
    return fallback;
  }

  /// Invokes and returns the result of the callback for the device category.
  ///
  /// Only the matching callback is executed. Evaluates [web] when [isWeb] is
  /// `true`, [mobile] for Android and iOS, [desktop] for macOS, Windows, and
  /// Linux, and [fallback] otherwise (including [TargetPlatform.fuchsia]).
  ///
  /// ```dart
  /// final action = defaultTargetPlatform.matchDevice(
  ///   () => 'Default',
  ///   mobile: () => 'Touch UI',
  ///   desktop: () => 'Desktop UI',
  ///   web: () => 'Web UI',
  /// );
  /// ```
  T matchDevice<T>(
    T Function() fallback, {
    T Function()? mobile,
    T Function()? desktop,
    T Function()? web,
    bool isWeb = kIsWeb,
  }) {
    return pickDevice<T Function()>(
      fallback,
      mobile: mobile,
      desktop: desktop,
      web: web,
      isWeb: isWeb,
    )();
  }
}
