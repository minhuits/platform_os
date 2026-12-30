# Platform OS

<img src="https://github.com/minhuits/platform_os/blob/master/images/image.webp?raw=true" width="70%" height="80%" alt="Platform OS"/>

## Platform & Design System Support

| Platform | OS | Design System | Compatible UI |
| :--- | :-: | :-: | :--- |
| **Android** | ✅ | ✅ | Material (`material`) |
| **iOS** | ✅ | ✅ | Cupertino (`cupertino`) |
| **macOS** | ✅ | ✅ | Cupertino, macOS UI (`macos_ui`) |
| **Windows** | ✅ | ✅ | Fluent UI (`fluent_ui`) |
| **Linux** | ✅ | ✅ | Yaru (`yaru`), Adwaita (`adwaita`) |
| **Fuchsia** | ✅ | ✅ | Material, Custom |
| **Web** | ✅ | ✅ | Material, Shadcn (`shadcn_ui`), Custom |

### Korean
`platform_os`는 플랫폼(Android, iOS, macOS, Windows, Linux, Fuchsia, Web)에 따라 **위젯, 테마, 값, 콜백**을 안전하고 간결하게 분기할 수 있도록 도와주는 경량 Flutter 패키지입니다.  
특정 UI 라이브러리에 의존하지 않아 **모든 디자인 시스템**과 함께 사용할 수 있습니다.

### English
`platform_os` is a lightweight Flutter package for branching **widgets, themes, values, and callbacks** across Android, iOS, macOS, Windows, Linux, Fuchsia, and Web.  
With no UI library dependency, it works seamlessly with **any design system**.

---

## Requirements

- Dart `^3.8.0`
- Flutter `>=3.32.0`

## Installation

```yaml
dependencies:
  platform_os: ^2.0.0
```

```dart
import 'package:platform_os/platform_os.dart';
```

> `TargetPlatform`, `defaultTargetPlatform`, and `kIsWeb` are re-exported from `package:platform_os/platform_os.dart`.

---

## Usage

### 1. `PlatformOS` Widget (위젯 분기)

Returns the widget matching the current platform, or `fallback` (defaults to `SizedBox.shrink()`).

```dart
const PlatformOS(
  fallback: Text('Default Platform'),
  iOS: Text('iOS Platform'),
  android: Text('Android Platform'),
  web: Text('Web Platform'),
)
```

### 2. `PlatformOS.builder` (지연 위젯 빌드)

Lazily builds only the widget for the active platform with `BuildContext`.

```dart
PlatformOS.builder(
  fallback: (context) => const Text('Default'),
  iOS: (context) => const CupertinoActivityIndicator(),
  android: (context) => const CircularProgressIndicator(),
)
```

### 3. `PlatformOS.theme` (플랫폼별 테마 커스터마이징)

Starts from a shared theme `data` and applies only the active platform's transform callback (such as `copyWith`) to any theme object.

```dart
MaterialApp(
  theme: PlatformOS.theme(
    ThemeData(useMaterial3: true),
    iOS: (data) => data.copyWith(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
    ),
    android: (data) => data.copyWith(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
    ),
  ),
  home: const PlatformOS(
    fallback: MyHomePage(title: 'Flutter Demo'),
    iOS: MyHomePage(title: 'Flutter Demo iOS'),
    android: MyHomePage(title: 'Flutter Demo Android'),
  ),
)
```

### 4. `TargetPlatformExtension` (값·로직·디바이스 분기 및 판별)

```dart
// Value selection (eager)
final padding = defaultTargetPlatform.pick(
  16.0,
  iOS: 20.0,
  web: 24.0,
);

// Callback execution (lazy)
final label = defaultTargetPlatform.match(
  () => 'Other',
  android: () => 'Android',
  iOS: () => 'iOS',
  web: () => 'Web',
);

// Device category branching (mobile / desktop / web)
final columns = defaultTargetPlatform.pickDevice(
  1,
  mobile: 1,
  desktop: 3,
  web: 2,
);

final deviceAction = defaultTargetPlatform.matchDevice(
  () => 'Default',
  mobile: () => 'Touch UI',
  desktop: () => 'Desktop UI',
  web: () => 'Web UI',
);

// Web-safe OS group checks
if (defaultTargetPlatform.isMobile) { /* Android or iOS (non-web) */ }
if (defaultTargetPlatform.isDesktop) { /* macOS, Windows, or Linux (non-web) */ }
if (defaultTargetPlatform.isApple) { /* iOS or macOS (non-web) */ }
```

### 5. Testing & Preview Overrides (테스트 및 프리뷰 오버라이드)

Pass `platform` or `isWeb` to preview or test any platform without mutating global state.

```dart
const PlatformOS(
  platform: TargetPlatform.iOS,
  iOS: Text('Preview iOS'),
  android: Text('Preview Android'),
)

const PlatformOS(
  isWeb: true,
  web: Text('Preview Web'),
)
```

---

## Full Example

```dart
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  bool _value = false;

  void _incrementCounter() => setState(() => _counter++);

  void onChanged(bool value) {
    setState(() {
      _value = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const PlatformOS(
              iOS: Text('iOS Platform Test: '),
              android: Text('Android Platform Test: '),
            ),
            Text('$_counter', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            PlatformOS(
              iOS: CupertinoSwitch(value: _value, onChanged: onChanged),
              android: Switch(value: _value, onChanged: onChanged),
            ),
            const SizedBox(height: 20),
            PlatformOS.builder(
              fallback: (context) => Text(
                'Built lazily on ${defaultTargetPlatform.name}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              iOS: (context) => Text(
                'Built lazily on iOS',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              android: (context) => Text(
                'Built lazily on Android',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const PlatformOS(
          iOS: Icon(Icons.add_home),
          android: Icon(Icons.add),
        ),
      ),
    );
  }
}
```
