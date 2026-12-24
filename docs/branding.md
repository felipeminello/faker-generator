# Icon and app name

## App icon

The icon (an ID card with a "just generated" sparkle, on the app's deep-purple
gradient) is drawn programmatically — there is no binary source file to edit.

```powershell
python tool/generate_icon.py     # redraw assets/icon/*, windows .ico, linux icons
dart run flutter_launcher_icons  # propagate to android/, ios/, macos/
```

`tool/generate_icon.py` needs Python 3 with `pillow` and `numpy`. Edit the
constants at the top of that script (colors, tilt) to restyle the icon.

Which tool owns what:

| Platform | Icon location | Written by |
| --- | --- | --- |
| Android | `android/app/src/main/res/{mipmap,drawable}-*/` | `flutter_launcher_icons` |
| iOS | `ios/Runner/Assets.xcassets/AppIcon.appiconset/` | `flutter_launcher_icons` |
| macOS | `macos/Runner/Assets.xcassets/AppIcon.appiconset/` | `flutter_launcher_icons` |
| Windows | `windows/runner/resources/app_icon.ico` | `tool/generate_icon.py` |
| Linux | window icon at runtime + `linux/packaging/icons/` | `tool/generate_icon.py` |

Windows is handled by the script instead of `flutter_launcher_icons` because the
package writes a single 256px frame, while the script embeds 16–256px frames for
a sharp taskbar icon. Linux has no `flutter_launcher_icons` support at all: the
GTK runner loads `assets/icon/app_icon.png` from the bundle at startup
(`linux/runner/my_application.cc`), and packaging uses
[linux/packaging/](../linux/packaging/README.md).

The `flutter_launcher_icons` configuration lives in the section of the same name
in [pubspec.yaml](../pubspec.yaml).

## Where the app name lives

The app was briefly called "Massa de Teste" (1.3) while it went through App Store
review; the rename was reverted once the App Store release was dropped.

"Fake Generator" is set per platform; update all of these together:

| Platform | File | Key |
| --- | --- | --- |
| Flutter | `lib/home/presentation/home_page.dart` | `appTitle` (the `AppBar` and `MaterialApp.title` in `lib/main.dart`) |
| Android | `android/app/src/main/AndroidManifest.xml` | `android:label` |
| iOS | `ios/Runner/Info.plist` | `CFBundleDisplayName`, `CFBundleName` |
| macOS | `macos/Runner/Configs/AppInfo.xcconfig` | `PRODUCT_NAME` — it also names the `.app`, so `tool/notarize.sh`, `macos/Runner.xcodeproj/project.pbxproj` and the `Runner.xcscheme` follow it |
| Linux | `linux/runner/my_application.cc`, `linux/packaging/*.desktop` | window title, `Name=` |
| Windows | `windows/runner/main.cpp`, `windows/runner/Runner.rc` | window title, `ProductName` |

The Dart package is `fake_generator`; the application id is
`br.dev.minello.fakegenerator` on every platform (no underscore, since Apple
bundle identifiers do not accept one). It is set in
`android/app/build.gradle.kts` (`namespace` + `applicationId`, plus the
`android/app/src/main/kotlin/br/dev/minello/fakegenerator/` package directory),
`ios/Runner.xcodeproj/project.pbxproj`,
`macos/Runner/Configs/AppInfo.xcconfig`, `linux/CMakeLists.txt`
(`APPLICATION_ID`) and `tool/generate_icon.py` (`LINUX_APP_ID`, which names the
generated hicolor icon files) — and it names the `.desktop` entry and the
icons under `linux/packaging/`, so those files must be renamed alongside it.
