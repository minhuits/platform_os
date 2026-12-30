/// Platform-aware widget, theme, value, and callback branching for Flutter.
///
/// Re-exports [TargetPlatform], [defaultTargetPlatform], and [kIsWeb] from
/// `package:flutter/foundation.dart` for convenience.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

export 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

part 'src/private.dart';
part 'src/extension.dart';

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
