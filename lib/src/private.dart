part of '../platform_os.dart';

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
