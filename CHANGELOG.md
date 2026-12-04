## 0.0.12

- Add opt-in glass notifications with an immutable `SnacklyGlassTheme`. Use host surface colors, Noor's dark card preset, or Snackly's light glass preset.
- Bound the backdrop blur to the notification and keep text and controls sharp. Glass becomes opaque in high contrast or when blur is set to zero.
- Support title-free glass messages and let long text wrap and scroll within the available safe space. Preserve the existing styles and notification lifecycle.
- Add dark, light, and photo backdrops, an opaque preview, and custom colors to the playground.
- Include screenshots of Noor glass, light glass, and Arabic glass over a photo in the README and pub.dev gallery.
- Cover long Arabic text, explicit RTL under either parent direction, actions, dismissal, high contrast, and keyboard placement in regression tests.
- Keep the existing Flutter SDK range with targeted Material compatibility annotations and strict analysis in CI.

## 0.0.11

- Refresh the README with a new cover and three screenshots captured from the runnable example. The gallery shows success, an Arabic RTL error with a retry action, and determinate progress in dark mode.
- Redesign the Flutter playground with a responsive live overlay preview, controls for five notification types and four styles, and top or bottom placement.
- Add in-app Arabic and English switching, light and dark themes, and a project-name field for trying a save notification. Retrying the example error replaces it with an upload at 45%.
- Update the screenshots used by pub.dev. This release keeps the Snackly runtime API, dependencies, and minimum Flutter and Dart versions from 0.0.10.

## 0.0.10

### Fixed

- Cancel the timer when a notification closes or is replaced so an old timeout cannot dismiss a newer notification.
- Clean up overlay entries when they close or their overlay is unmounted. Ignore calls made with an unmounted context or without an overlay.
- Keep bottom notifications above the software keyboard. Honor vertical margins and safe areas, wrap actions on narrow layouts, and cap the width on large screens.
- Apply the global close-button, swipe, and bounce settings. Make the loading progress switch control both the spinner and the determinate bar.
- Use stronger default text contrast, labeled close controls, screen-reader announcements, and reduced-motion support. Keep actionable notifications visible when accessible navigation is enabled.
- Inherit the caller's text direction for the entire notification and allow a per-call override.

### Added

- Public `Snackly.isShowing` status and an optional `closeButtonLabel` for custom localization.
- A runnable Arabic and English example, regression tests, and CI on the minimum and current stable Flutter SDKs.

### Maintenance

- Correct the Flutter SDK declaration to 3.32.1 or newer and replace deprecated color APIs.
- Remove documentation images from the runtime asset bundle while retaining pub.dev screenshots.
- Document the supported API, replacement behavior, and upgrade from 0.0.9.

## 0.0.9

- Published the overlay-based rewrite with visual styles, gestures, loading, and progress. Included the small-screen layout and color fixes from 0.0.8.

## 0.0.8

### Added
- 🚀 Complete Rewrite - Built from scratch with modern Flutter architecture
- 🎨 4 Visual Styles - Filled, Outlined, Minimal, and Elevated designs
- ⚡ Advanced Animations - Elastic bounce effects with smooth transitions
- 🎮 Gesture Controls - Swipe to dismiss and tap interactions
- 📱 Smart Positioning - Intelligent top/bottom placement with safe areas
- 🔧 Modular Architecture - Clean, maintainable, and extensible code
- 🌈 Theme System - Comprehensive theming with gradient support
- 🎯 Loading States - Built-in loading indicators with progress tracking
-  📐 Responsive Design - Adaptive layouts for all screen sizes
- 🌍 Enhanced RTL - Superior Arabic and Persian language support
- ♿ Accessibility - Screen reader support and high contrast modes

### Fixed
- Improved responsiveness on small devices.
- Fixed Colors To Visible Text 
