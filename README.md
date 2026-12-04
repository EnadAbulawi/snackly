# Snackly

![Snackly · Snackbars for Flutter](assets/readme/cover.webp)

Customizable Flutter snackbar overlays for confirmations, errors, actions, and
loading states. Snackly uses the nearest Flutter `Overlay` and follows the
caller's text direction, including Arabic and other RTL layouts.

[![pub.dev](https://img.shields.io/pub/v/snackly.svg)](https://pub.dev/packages/snackly)
[![Flutter checks](https://github.com/EnadAbulawi/snackly/actions/workflows/checks.yml/badge.svg)](https://github.com/EnadAbulawi/snackly/actions/workflows/checks.yml)

## See it in action

![Snackly playground showing a success notification at the bottom of a Flutter overlay](assets/readme/playground-success.png)

| Arabic and right-to-left layout | Progress in dark mode |
| --- | --- |
| [![Outlined Arabic error with a retry action at the top of the overlay](assets/readme/playground-rtl.png)](assets/readme/playground-rtl.png) | [![Dark playground showing an upload at 45 percent](assets/readme/playground-loading.png)](assets/readme/playground-loading.png) |

The playground lets you try five notification types, all four styles, and top
or bottom placement. The preview uses the same Snackly API as your app.

## Install

```sh
flutter pub add snackly
```

Snackly requires Flutter 3.32.1 and Dart 3.8.1 or newer. To upgrade from
`0.0.11`, use `flutter pub add "snackly:^0.0.12"`.

## Show a notification

```dart
import 'package:snackly/snackly.dart';

// Use a context below your application's Navigator or Overlay.
Snackly.success(
  context: context,
  title: 'Settings saved',
  message: 'Your preferences are ready.',
);
```

Use `Snackly.error`, `Snackly.warning`, or `Snackly.info` for the other common
message types. `Snackly.show` accepts custom colors, gradients, leading and
trailing widgets, and an action callback.

```dart
Snackly.show(
  context: context,
  title: 'تعذّر الرفع',
  message: 'تحقّق من الاتصال بالإنترنت.',
  type: SnackbarType.error,
  style: SnackbarStyle.outlined,
  position: SnackbarPosition.top,
  textDirection: TextDirection.rtl,
  actionLabel: 'أعد المحاولة',
  onActionPressed: retryUpload,
  showCloseButton: true,
  closeButtonLabel: 'إغلاق',
);
```

Import `package:flutter/widgets.dart` for `TextDirection` if your file
does not already import Flutter's Material or Widgets library. Supply your own
`retryUpload` callback. `textDirection` and `closeButtonLabel` are optional.
By default, Snackly uses the ambient direction and localized Material close label.

## Loading and dismissal

```dart
Snackly.loading(
  context: context,
  title: 'Uploading',
  progressValue: 0.45,
  showCloseButton: true,
);

// Once the upload completes or is cancelled:
Snackly.hide();
```

- A loading notification uses a spinner when `progressValue` is omitted and
  a progress bar for a value between `0` and `1`. Setting
  `showProgressIndicator: false` hides progress indicators.
- Snackly displays one notification at a time. Showing another replaces it.
  `Snackly.isShowing` reports whether Snackly has a current notification.
- Loading stays visible until dismissed or replaced. Other messages
  normally expire after their duration. Notifications with interactive controls
  stay visible when accessible navigation is enabled.
- An unmounted context or a context without an overlay is ignored. After
  asynchronous work, still check `context.mounted` before doing UI work.

## Appearance and defaults

Choose `filled`, `outlined`, `minimal`, or `elevated` with `SnackbarStyle`.
Bottom notifications avoid the software keyboard. Long actions wrap on narrow
layouts. Notifications follow the system reduced-motion preference.

Set `SnacklyConfig.defaultDuration`, `defaultPosition`, `defaultStyle`,
`showCloseButton`, `enableSwipeToClose`, or `enableBounceAnimation` before
showing a notification. An explicit `showCloseButton` overrides the global
setting. `Snackly.error` defaults to a visible close button and the long
duration.

## Glass notifications

![Noor glass success notification over green and gold lighting](assets/readme/glass-noor.webp)

| Arabic glass over a photo | Light glass warning |
| --- | --- |
| [![Arabic glass error notification with a retry action over an olive grove](assets/readme/glass-photo-rtl.webp)](assets/readme/glass-photo-rtl.webp) | [![Light glass warning notification in the playground](assets/readme/glass-light.webp)](assets/readme/glass-light.webp) |

```dart
import 'package:flutter/widgets.dart';
import 'package:snackly/snackly.dart';

Snackly.show(
  context: context,
  message: 'تحقّق من اتصالك ثم أعد محاولة رفع الملفات.',
  type: SnackbarType.error,
  glassTheme: SnacklyGlassTheme.noor,
  textDirection: TextDirection.rtl,
  actionLabel: 'إعادة المحاولة',
  onActionPressed: retryUpload,
  showCloseButton: true,
  closeButtonLabel: 'إغلاق',
);
```

Pass `glassTheme` to select glass for a single notification. The four existing
`SnackbarStyle` values and their default behavior stay available. A glass
notification can omit its title and scroll if its content exceeds the space
above the keyboard or within the overlay.

- `const SnacklyGlassTheme()` uses the host Material surface and text colors.
- `SnacklyGlassTheme.noor` uses Noor's dark card material and palette.
  `SnacklyGlassTheme.light` is Snackly's light adaptation.
- Use `copyWith` to adjust blur sigma, corner radius, surface tint and opacity,
  highlight, rim, type accents, typography, spacing, or icon visibility.
  Direct `Snackly.show` color, radius, margin, and padding overrides take
  precedence. Supply your own `icon`, `customIcon`, or `leading` as usual.
- `copyWith(blurSigma: 0)` uses an opaque backing. High contrast also uses the
  opaque backing. The blur samples the app's existing content within the card
  bounds, so the host can keep its own background.

## Try the Arabic and English example

Open the [example](example/lib/main.dart) and choose a type, style, and
placement. Switch between Arabic and English or toggle the dark theme in the
header. Pick **Glass** for the Noor, light, and photo backdrops and controls
for opaque glass and custom colors. Use **Retry** on an error to replace it
with an upload at 45%, or enter a project name and press Enter to test a save
while editing.

```sh
cd example
flutter pub get
flutter run -d chrome
```

See the [API reference](https://pub.dev/documentation/snackly/latest/) and
[changelog](CHANGELOG.md) for more information. Released under the [MIT
license](LICENSE).
