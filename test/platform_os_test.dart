import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_os/platform_os.dart';

Widget _wrap(Widget child) {
  return Directionality(textDirection: TextDirection.ltr, child: child);
}

void main() {
  group('TargetPlatformExtension getters', () {
    test('isMobile returns true only for android and iOS', () {
      expect(TargetPlatform.android.isMobile, isTrue);
      expect(TargetPlatform.iOS.isMobile, isTrue);
      expect(TargetPlatform.macOS.isMobile, isFalse);
      expect(TargetPlatform.windows.isMobile, isFalse);
      expect(TargetPlatform.linux.isMobile, isFalse);
      expect(TargetPlatform.fuchsia.isMobile, isFalse);
    });

    test('isDesktop returns true only for macOS, windows, and linux', () {
      expect(TargetPlatform.macOS.isDesktop, isTrue);
      expect(TargetPlatform.windows.isDesktop, isTrue);
      expect(TargetPlatform.linux.isDesktop, isTrue);
      expect(TargetPlatform.android.isDesktop, isFalse);
      expect(TargetPlatform.iOS.isDesktop, isFalse);
      expect(TargetPlatform.fuchsia.isDesktop, isFalse);
    });

    test('isApple returns true only for iOS and macOS', () {
      expect(TargetPlatform.iOS.isApple, isTrue);
      expect(TargetPlatform.macOS.isApple, isTrue);
      expect(TargetPlatform.android.isApple, isFalse);
      expect(TargetPlatform.windows.isApple, isFalse);
      expect(TargetPlatform.linux.isApple, isFalse);
      expect(TargetPlatform.fuchsia.isApple, isFalse);
    });
  });

  group('TargetPlatformExtension.pick', () {
    test('returns matching value for each native platform', () {
      for (final platform in TargetPlatform.values) {
        final result = platform.pick(
          'fallback',
          android: 'android',
          iOS: 'iOS',
          fuchsia: 'fuchsia',
          macOS: 'macOS',
          windows: 'windows',
          linux: 'linux',
          web: 'web',
          isWeb: false,
        );
        expect(result, platform.name);
      }
    });

    test('returns fallback when platform value is omitted', () {
      expect(
        TargetPlatform.linux.pick('fallback', android: 'android', isWeb: false),
        'fallback',
      );
    });

    test('returns web or fallback when isWeb is true', () {
      expect(
        TargetPlatform.iOS.pick(
          'fallback',
          iOS: 'iOS',
          web: 'web',
          isWeb: true,
        ),
        'web',
      );
      expect(
        TargetPlatform.iOS.pick('fallback', iOS: 'iOS', isWeb: true),
        'fallback',
      );
    });
  });

  group('TargetPlatformExtension.match', () {
    test('lazily invokes only the matching platform callback', () {
      final called = <String>[];

      final result = TargetPlatform.iOS.match(
        () {
          called.add('fallback');
          return 'fallback';
        },
        android: () {
          called.add('android');
          return 'android';
        },
        iOS: () {
          called.add('iOS');
          return 'iOS';
        },
        web: () {
          called.add('web');
          return 'web';
        },
        isWeb: false,
      );

      expect(result, 'iOS');
      expect(called, ['iOS']);
    });

    test('invokes web callback when isWeb is true', () {
      final called = <String>[];

      final result = TargetPlatform.android.match(
        () {
          called.add('fallback');
          return 'fallback';
        },
        android: () {
          called.add('android');
          return 'android';
        },
        web: () {
          called.add('web');
          return 'web';
        },
        isWeb: true,
      );

      expect(result, 'web');
      expect(called, ['web']);
    });

    test('invokes fallback callback when matching callback is omitted', () {
      final called = <String>[];

      final result = TargetPlatform.windows.match(
        () {
          called.add('fallback');
          return 'fallback';
        },
        android: () {
          called.add('android');
          return 'android';
        },
        isWeb: false,
      );

      expect(result, 'fallback');
      expect(called, ['fallback']);
    });
  });

  group('TargetPlatformExtension.pickDevice', () {
    test('resolves mobile, desktop, web, and fallback', () {
      expect(
        TargetPlatform.android.pickDevice(
          'fallback',
          mobile: 'mobile',
          desktop: 'desktop',
          web: 'web',
          isWeb: false,
        ),
        'mobile',
      );
      expect(
        TargetPlatform.macOS.pickDevice(
          'fallback',
          mobile: 'mobile',
          desktop: 'desktop',
          web: 'web',
          isWeb: false,
        ),
        'desktop',
      );
      expect(
        TargetPlatform.fuchsia.pickDevice(
          'fallback',
          mobile: 'mobile',
          desktop: 'desktop',
          web: 'web',
          isWeb: false,
        ),
        'fallback',
      );
      expect(
        TargetPlatform.android.pickDevice(
          'fallback',
          mobile: 'mobile',
          desktop: 'desktop',
          web: 'web',
          isWeb: true,
        ),
        'web',
      );
      expect(
        TargetPlatform.android.pickDevice(
          'fallback',
          mobile: 'mobile',
          isWeb: true,
        ),
        'fallback',
      );
    });
  });

  group('TargetPlatformExtension.matchDevice', () {
    test('lazily invokes only the matching device callback', () {
      final called = <String>[];

      final mobileResult = TargetPlatform.iOS.matchDevice(
        () {
          called.add('fallback');
          return 'fallback';
        },
        mobile: () {
          called.add('mobile');
          return 'mobile';
        },
        desktop: () {
          called.add('desktop');
          return 'desktop';
        },
        web: () {
          called.add('web');
          return 'web';
        },
        isWeb: false,
      );

      expect(mobileResult, 'mobile');
      expect(called, ['mobile']);

      called.clear();
      final webResult = TargetPlatform.iOS.matchDevice(
        () {
          called.add('fallback');
          return 'fallback';
        },
        mobile: () {
          called.add('mobile');
          return 'mobile';
        },
        web: () {
          called.add('web');
          return 'web';
        },
        isWeb: true,
      );

      expect(webResult, 'web');
      expect(called, ['web']);
    });
  });

  group('PlatformOS widget', () {
    testWidgets('renders matching platform widget via platform override', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const PlatformOS(
            platform: TargetPlatform.iOS,
            android: Text('Android'),
            iOS: Text('iOS'),
            web: Text('Web'),
          ),
        ),
      );

      expect(find.text('iOS'), findsOneWidget);
      expect(find.text('Android'), findsNothing);
      expect(find.text('Web'), findsNothing);
    });

    testWidgets('renders SizedBox.shrink by default when unmatched', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const PlatformOS(
            platform: TargetPlatform.linux,
            android: Text('Android'),
          ),
        ),
      );

      expect(find.byType(SizedBox), findsOneWidget);
      expect(find.text('Android'), findsNothing);
    });

    testWidgets('renders custom fallback when unmatched', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const PlatformOS(
            platform: TargetPlatform.windows,
            fallback: Text('Fallback'),
            android: Text('Android'),
          ),
        ),
      );

      expect(find.text('Fallback'), findsOneWidget);
    });

    testWidgets('renders web widget when isWeb is true', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const PlatformOS(
            isWeb: true,
            platform: TargetPlatform.iOS,
            iOS: Text('iOS'),
            web: Text('Web'),
          ),
        ),
      );

      expect(find.text('Web'), findsOneWidget);
      expect(find.text('iOS'), findsNothing);
    });

    testWidgets('uses defaultTargetPlatform when platform is not specified', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await tester.pumpWidget(
        _wrap(const PlatformOS(macOS: Text('macOS'), android: Text('Android'))),
      );

      expect(find.text('macOS'), findsOneWidget);
    });
  });

  group('PlatformOS.builder', () {
    testWidgets('lazily builds only the matching platform widget', (
      tester,
    ) async {
      final built = <String>[];

      await tester.pumpWidget(
        _wrap(
          PlatformOS.builder(
            platform: TargetPlatform.android,
            fallback: (context) {
              built.add('fallback');
              return const Text('Fallback');
            },
            android: (context) {
              built.add('android');
              return const Text('Android');
            },
            iOS: (context) {
              built.add('iOS');
              return const Text('iOS');
            },
          ),
        ),
      );

      expect(find.text('Android'), findsOneWidget);
      expect(built, ['android']);
    });

    testWidgets(
      'supports isWeb override and default SizedBox.shrink fallback',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            PlatformOS.builder(
              isWeb: true,
              android: (context) => const Text('Android'),
              web: (context) => const Text('Web'),
            ),
          ),
        );
        expect(find.text('Web'), findsOneWidget);

        await tester.pumpWidget(
          _wrap(
            PlatformOS.builder(
              platform: TargetPlatform.linux,
              android: (context) => const Text('Android'),
            ),
          ),
        );
        expect(find.byType(SizedBox), findsOneWidget);
      },
    );
  });

  group('PlatformOS.theme', () {
    test('invokes only matching platform transform with theme data', () {
      final called = <String>[];

      final result = PlatformOS.theme(
        'default',
        android: (data) {
          called.add('android');
          return '$data-android';
        },
        iOS: (data) {
          called.add('iOS');
          return '$data-iOS';
        },
        web: (data) {
          called.add('web');
          return '$data-web';
        },
        platform: TargetPlatform.iOS,
      );

      expect(result, 'default-iOS');
      expect(called, ['iOS']);
    });

    test('returns data unchanged when platform callback is omitted', () {
      final result = PlatformOS.theme(
        'default',
        android: (data) => '$data-android',
        platform: TargetPlatform.linux,
      );

      expect(result, 'default');
    });

    test('supports isWeb override', () {
      final result = PlatformOS.theme(
        'default',
        iOS: (data) => '$data-iOS',
        web: (data) => '$data-web',
        platform: TargetPlatform.iOS,
        isWeb: true,
      );

      expect(result, 'default-web');
    });
  });
}
