# Snackly

Customizable Flutter snackbar overlays for confirmations, errors, actions, and
loading states. Snackly uses the nearest Flutter `Overlay` and follows the
caller's text direction, including Arabic and other RTL layouts.

[![pub.dev](https://img.shields.io/pub/v/snackly.svg)](https://pub.dev/packages/snackly)
[![Flutter checks](https://github.com/EnadAbulawi/snackly/actions/workflows/checks.yml/badge.svg)](https://github.com/EnadAbulawi/snackly/actions/workflows/checks.yml)

## Install

```sh
flutter pub add snackly
```

Snackly 0.0.10 requires Flutter 3.32.1 and Dart 3.8.1 or newer. If your app
already pins `^0.0.9`, update its constraint to `^0.0.10`.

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

## Try the Arabic and English example

The [example](example/lib/main.dart) demonstrates language switching, actions,
loading with progress, and placement near the software keyboard.

```sh
cd example
flutter pub get
flutter run -d chrome
```

See the [API reference](https://pub.dev/documentation/snackly/latest/) and
[changelog](CHANGELOG.md) for more information. Released under the [MIT
license](LICENSE).
