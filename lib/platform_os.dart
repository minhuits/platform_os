/// Platform-aware widget, theme, value, and callback branching for Flutter.
///
/// Re-exports [TargetPlatform], [defaultTargetPlatform], and [kIsWeb] from
/// `package:flutter/foundation.dart` for convenience.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

export 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Renders a widget based on the current platform OS.
///
/// Selects the widget matching [platform] (or [defaultTargetPlatform] when
/// `null`). When running on the web (or when [isWeb] is `true`), [web] takes
/// precedence. If no matching widget is provided, [fallback] is rendered
/// (defaults to [SizedBox.shrink]).
///
/// ```dart
/// const PlatformOS(
///   fallback: Text('Default'),
///   iOS: Text('iOS'),
///   android: Text('Android'),
///   web: Text('Web'),
/// )
/// ```
///
/// Use [PlatformOS.builder] when platform widgets are expensive to construct
/// or need a descendant [BuildContext].
final class PlatformOS extends StatelessWidget {
  /// Creates a widget that selects a child widget for the current platform.
  const PlatformOS({
    super.key,
    this.fallback = const SizedBox.shrink(),
    this.android,
    this.iOS,
    this.fuchsia,
    this.macOS,
    this.windows,
    this.linux,
    this.web,
    this.platform,
    this.isWeb,
  });

  /// The widget rendered when no matching platform widget is provided.
  ///
  /// Defaults to [SizedBox.shrink].
  final Widget fallback;

  /// The widget rendered on [TargetPlatform.android].
  final Widget? android;

  /// The widget rendered on [TargetPlatform.iOS].
  final Widget? iOS;

  /// The widget rendered on [TargetPlatform.fuchsia].
  final Widget? fuchsia;

  /// The widget rendered on [TargetPlatform.macOS].
  final Widget? macOS;

  /// The widget rendered on [TargetPlatform.windows].
  final Widget? windows;

  /// The widget rendered on [TargetPlatform.linux].
  final Widget? linux;

  /// The widget rendered when running on the web.
  final Widget? web;

  /// The optional platform override for testing or previews.
  ///
  /// When `null`, [defaultTargetPlatform] is used.
  /// When non-`null` and [isWeb] is `null`, web detection is disabled so the
  /// specified [platform] takes precedence even on Flutter Web.
  final TargetPlatform? platform;

  /// The optional web override for testing or previews.
  ///
  /// When `null`, defaults to [kIsWeb] if [platform] is `null`, or `false` if
  /// [platform] is explicitly provided.
  final bool? isWeb;

  /// Builds only the widget for the current platform lazily.
  ///
  /// Wraps the selected [WidgetBuilder] in a [Builder] so only the active
  /// platform's builder is invoked. When no matching builder is provided,
  /// [fallback] is invoked, or [SizedBox.shrink] is returned if [fallback] is
  /// `null`.
  ///
  /// Pass [platform] or [isWeb] to override platform detection in tests or
  /// previews.
  ///
  /// ```dart
  /// PlatformOS.builder(
  ///   fallback: (context) => const Text('Default'),
  ///   iOS: (context) => const Text('iOS'),
  ///   android: (context) => const Text('Android'),
  /// )
  /// ```
  static Widget builder({
    Key? key,
    WidgetBuilder? fallback,
    WidgetBuilder? android,
    WidgetBuilder? iOS,
    WidgetBuilder? fuchsia,
    WidgetBuilder? macOS,
    WidgetBuilder? windows,
    WidgetBuilder? linux,
    WidgetBuilder? web,
    TargetPlatform? platform,
    bool? isWeb,
  }) {
    return Builder(
      key: key,
      builder: (context) {
        return platform.orDefault.pick<WidgetBuilder>(
          fallback ?? _defaultBuilder,
          android: android,
          iOS: iOS,
          fuchsia: fuchsia,
          macOS: macOS,
          windows: windows,
          linux: linux,
          web: web,
          isWeb: isWeb.resolveIsWeb(platform),
        )(context);
      },
    );
  }

  /// Customizes a theme [data] object for the current platform.
  ///
  /// Works with any design system theme, including Material, Cupertino,
  /// Fluent UI, macOS UI, Shadcn, or custom theme classes.
  ///
  /// Only the callback matching the active platform is invoked with [data].
  /// If no callback is provided for the current platform, [data] is returned
  /// unchanged. Pass [platform] or [isWeb] to override platform detection in
  /// tests or previews.
  ///
  /// ```dart
  /// PlatformOS.theme(
  ///   ThemeData(useMaterial3: true),
  ///   iOS: (data) => data.copyWith(
  ///     colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
  ///   ),
  ///   android: (data) => data.copyWith(
  ///     colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
  ///   ),
  /// )
  /// ```
  static T theme<T extends Object>(
    T data, {
    T Function(T data)? android,
    T Function(T data)? iOS,
    T Function(T data)? fuchsia,
    T Function(T data)? macOS,
    T Function(T data)? windows,
    T Function(T data)? linux,
    T Function(T data)? web,
    TargetPlatform? platform,
    bool? isWeb,
  }) {
    return platform.orDefault.pick<T Function(T)>(
      (data) => data,
      android: android,
      iOS: iOS,
      fuchsia: fuchsia,
      macOS: macOS,
      windows: windows,
      linux: linux,
      web: web,
      isWeb: isWeb.resolveIsWeb(platform),
    )(data);
  }

  @override
  Widget build(BuildContext context) {
    return platform.orDefault.pick(
      fallback,
      android: android,
      iOS: iOS,
      fuchsia: fuchsia,
      macOS: macOS,
      windows: windows,
      linux: linux,
      web: web,
      isWeb: isWeb.resolveIsWeb(platform),
    );
  }
}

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

// Private helpers
Widget _defaultBuilder(BuildContext context) => const SizedBox.shrink();

extension on TargetPlatform? {
  TargetPlatform get orDefault => this ?? defaultTargetPlatform;
}

extension on TargetPlatform {
  bool get isNativeApple =>
      this == TargetPlatform.iOS || this == TargetPlatform.macOS;
  bool get isNativeMobile =>
      this == TargetPlatform.android || this == TargetPlatform.iOS;
  bool get isNativeDesktop =>
      this == TargetPlatform.macOS ||
      this == TargetPlatform.windows ||
      this == TargetPlatform.linux;
}

extension on bool? {
  bool resolveIsWeb(TargetPlatform? platform) =>
      this ?? (platform == null && kIsWeb);
}
