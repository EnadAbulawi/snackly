import 'dart:ui' show ImageFilter;

// Exercise the Material API used by existing apps on the minimum SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snackly/snackly.dart';

Future<BuildContext> mountApp(
  WidgetTester tester, {
  double keyboard = 0,
  TextDirection direction = TextDirection.ltr,
  bool accessibleNavigation = false,
  bool disableAnimations = false,
  bool highContrast = false,
  double textScale = 1,
}) async {
  late BuildContext caller;
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          viewInsets: EdgeInsets.only(bottom: keyboard),
          accessibleNavigation: accessibleNavigation,
          disableAnimations: disableAnimations,
          highContrast: highContrast,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Directionality(
        textDirection: direction,
        child: Builder(
          builder: (context) {
            caller = context;
            return const Scaffold();
          },
        ),
      ),
    ),
  );
  return caller;
}

Future<void> finish(WidgetTester tester) async {
  Snackly.hide();
  await tester.pump();
}

void main() {
  setUp(() {
    SnacklyConfig.enableHapticFeedback = false;
  });

  tearDown(() {
    SnacklyConfig.enableHapticFeedback = true;
    SnacklyConfig.enableBounceAnimation = true;
    SnacklyConfig.enableAutoHide = true;
    SnacklyConfig.showCloseButton = false;
  });

  testWidgets('a replaced timeout cannot close a persistent loading notice', (
    tester,
  ) async {
    final context = await mountApp(tester);
    Snackly.success(
      context: context,
      title: 'First',
      duration: const Duration(seconds: 2),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    Snackly.loading(context: context, title: 'Upload', progressValue: 0.45);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('First'), findsNothing);
    expect(find.text('Upload'), findsOneWidget);
    expect(Snackly.isShowing, isTrue);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      0.45,
    );
    await finish(tester);
  });

  testWidgets('replacement gets its own full timeout', (tester) async {
    final context = await mountApp(tester);
    Snackly.success(context: context, title: 'First');
    await tester.pump(const Duration(seconds: 3));
    Snackly.success(context: context, title: 'Second');
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Second'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Second'), findsNothing);
    expect(Snackly.isShowing, isFalse);
  });

  testWidgets('overlay teardown cancels its pending timeout', (tester) async {
    final context = await mountApp(tester);
    Snackly.success(context: context, title: 'First');
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(Snackly.isShowing, isFalse);
    Snackly.success(context: context, title: 'Detached');
    expect(Snackly.isShowing, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an old close animation cannot remove a replacement', (
    tester,
  ) async {
    final context = await mountApp(tester);
    Snackly.error(context: context, title: 'First');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Close'));
    await tester.pump(const Duration(milliseconds: 50));
    Snackly.loading(context: context, title: 'Replacement');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Replacement'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets('the close option follows global and explicit settings', (
    tester,
  ) async {
    final context = await mountApp(tester);
    SnacklyConfig.showCloseButton = true;
    Snackly.success(context: context, title: 'Saved');
    await tester.pump();
    expect(find.byTooltip('Close'), findsOneWidget);
    Snackly.success(context: context, title: 'Saved', showCloseButton: false);
    await tester.pump();
    expect(find.byTooltip('Close'), findsNothing);
    await finish(tester);
  });

  testWidgets('bottom uses keyboard inset plus the supplied margin', (
    tester,
  ) async {
    final context = await mountApp(tester, keyboard: 280);
    Snackly.show(
      context: context,
      title: 'Saved',
      message: '',
      margin: const EdgeInsets.only(bottom: 26),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final snackbar = find
        .ancestor(
          of: find.text('Saved'),
          matching: find.byType(SlideTransition),
        )
        .first;
    expect(tester.getRect(snackbar).bottom, 600 - 280 - 26);
    await finish(tester);
  });

  testWidgets('a long action wraps on narrow screens with larger text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final context = await mountApp(tester, textScale: 1.6);
    const label = 'Retry uploading this very long file again now';
    var invoked = false;
    Snackly.error(
      context: context,
      title: 'Upload failed',
      actionLabel: label,
      onActionPressed: () => invoked = true,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text(label)).dy,
      greaterThan(tester.getBottomLeft(find.text('Upload failed')).dy),
    );
    await tester.tap(find.text(label));
    expect(invoked, isTrue);
    await finish(tester);
  });

  testWidgets('loading switch hides both kinds of progress indicators', (
    tester,
  ) async {
    final context = await mountApp(tester);
    Snackly.loading(
      context: context,
      title: 'Upload',
      showProgressIndicator: false,
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    Snackly.loading(
      context: context,
      title: 'Upload',
      progressValue: 0.5,
      showProgressIndicator: false,
    );
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await finish(tester);
  });

  testWidgets('the whole layout inherits and can override RTL', (tester) async {
    final context = await mountApp(tester, direction: TextDirection.rtl);
    final title = find.text('تم الحفظ');
    final icon = find.byIcon(Icons.check_circle_rounded);
    Snackly.success(context: context, title: 'تم الحفظ');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
    expect(tester.getCenter(icon).dx, greaterThan(tester.getCenter(title).dx));
    Snackly.success(
      context: context,
      title: 'تم الحفظ',
      textDirection: TextDirection.ltr,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(Directionality.of(tester.element(title)), TextDirection.ltr);
    expect(tester.getCenter(icon).dx, lessThan(tester.getCenter(title).dx));
    await finish(tester);
  });

  testWidgets('accessible navigation keeps actionable messages visible', (
    tester,
  ) async {
    final context = await mountApp(tester, accessibleNavigation: true);
    Snackly.show(
      context: context,
      title: 'Saved',
      message: '',
      closeButtonLabel: 'إغلاق',
      showCloseButton: true,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byTooltip('إغلاق'), findsOneWidget);
    final liveRegions = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((widget) => widget.properties.liveRegion == true);
    expect(liveRegions, isNotEmpty);
    await finish(tester);
  });

  testWidgets('reduced motion displays and closes on the first frame', (
    tester,
  ) async {
    final context = await mountApp(tester, disableAnimations: true);
    Snackly.error(context: context, title: 'Error');
    await tester.pump();
    final fade = find
        .ancestor(of: find.text('Error'), matching: find.byType(FadeTransition))
        .first;
    expect(tester.widget<FadeTransition>(fade).opacity.value, 1);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(find.text('Error'), findsNothing);
    expect(Snackly.isShowing, isFalse);
  });

  test('default filled themes meet minimum normal-text contrast', () {
    for (final theme in SnacklyConfig.themes.values) {
      final foreground = theme.textColor!.computeLuminance();
      final background = theme.backgroundColor!.computeLuminance();
      expect(
        (foreground + 0.05) / (background + 0.05),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  testWidgets('Noor glass blurs behind a clipped surface and sharp content', (
    tester,
  ) async {
    final context = await mountApp(tester);
    Snackly.show(
      context: context,
      message: 'Saved',
      glassTheme: SnacklyGlassTheme.noor,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final blur = find.byType(BackdropFilter);
    expect(blur, findsOneWidget);
    expect(
      tester.widget<BackdropFilter>(blur).filter,
      ImageFilter.blur(sigmaX: 22, sigmaY: 22),
    );
    final clip = find
        .ancestor(of: blur, matching: find.byType(ClipRRect))
        .first;
    expect(
      tester.widget<ClipRRect>(clip).borderRadius,
      BorderRadius.circular(24),
    );
    expect(
      find.descendant(of: blur, matching: find.text('Saved')),
      findsNothing,
    );
    expect(
      tester.widget<Text>(find.text('Saved')).style?.color,
      const Color(0xFFE3EAE4),
    );
    await finish(tester);
  });

  for (final direction in TextDirection.values) {
    testWidgets('glass keeps Arabic direction with a ${direction.name} parent', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 650);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final context = await mountApp(
        tester,
        direction: direction,
        textScale: 1.65,
      );
      const message =
          'تحقّق من اتصالك بالإنترنت ثم أعد محاولة رفع الملفات. تبقى الملفات المحفوظة في مساحة العمل متاحة حتى تتمكّن من المتابعة.';
      const action = 'إعادة محاولة الرفع';
      const iconKey = ValueKey('custom Arabic icon');
      var pressed = false;
      Snackly.show(
        context: context,
        message: message,
        glassTheme: SnacklyGlassTheme.noor,
        textDirection: TextDirection.rtl,
        customIcon: const Icon(Icons.upload, key: iconKey),
        actionLabel: action,
        onActionPressed: () => pressed = true,
        showCloseButton: true,
        closeButtonLabel: 'إغلاق',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final text = find.text(message);
      final icon = find.byKey(iconKey);
      final close = find.byTooltip('إغلاق');
      expect(Directionality.of(tester.element(text)), TextDirection.rtl);
      expect(tester.widget<Text>(text).maxLines, isNull);
      expect(tester.getCenter(icon).dx, greaterThan(tester.getCenter(text).dx));
      expect(tester.getCenter(close).dx, lessThan(tester.getCenter(text).dx));
      expect(
        tester.getTopLeft(find.text(action)).dy,
        greaterThan(
          tester.getBottomLeft(find.byType(SingleChildScrollView)).dy,
        ),
      );
      final scrollable = find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(Scrollable),
      );
      final position = tester.state<ScrollableState>(scrollable).position;
      expect(position.maxScrollExtent, greaterThan(0));
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(0));
      expect(
        tester.getSize(find.byType(IconButton)).width,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.text(action));
      expect(pressed, isTrue);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(Snackly.isShowing, isFalse);
      expect(tester.takeException(), isNull);
      await finish(tester);
    });
  }

  testWidgets('opaque glass skips blur and applies overrides above keyboard', (
    tester,
  ) async {
    final context = await mountApp(tester, keyboard: 240);
    const surface = Color(0xFF211838);
    Snackly.show(
      context: context,
      message: 'A customized notice',
      glassTheme: SnacklyGlassTheme.noor.copyWith(
        blurSigma: 0,
        surfaceColor: surface,
        showIcon: false,
        margin: const EdgeInsets.only(bottom: 28),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byIcon(Icons.info_rounded), findsNothing);
    final box = find.byWidgetPredicate(
      (widget) => widget is ColoredBox && widget.color == surface,
    );
    expect(tester.getRect(box).bottom, 600 - 240 - 28);
    await finish(tester);
  });

  testWidgets('high contrast glass is opaque and closes without motion', (
    tester,
  ) async {
    final context = await mountApp(
      tester,
      highContrast: true,
      disableAnimations: true,
    );
    Snackly.error(
      context: context,
      title: 'Retry later',
      glassTheme: SnacklyGlassTheme.light,
    );
    await tester.pump();
    expect(find.byType(BackdropFilter), findsNothing);
    final fade = find
        .ancestor(
          of: find.text('Retry later'),
          matching: find.byType(FadeTransition),
        )
        .first;
    expect(tester.widget<FadeTransition>(fade).opacity.value, 1);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(Snackly.isShowing, isFalse);
  });

  testWidgets('a glass timeout cannot dismiss its replacement', (tester) async {
    final context = await mountApp(tester);
    Snackly.success(
      context: context,
      title: 'Saved',
      glassTheme: const SnacklyGlassTheme(),
      duration: const Duration(seconds: 1),
    );
    await tester.pump();
    Snackly.loading(
      context: context,
      title: 'Uploading',
      glassTheme: const SnacklyGlassTheme(),
      progressValue: .4,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Saved'), findsNothing);
    expect(find.text('Uploading'), findsOneWidget);
    expect(Snackly.isShowing, isTrue);
    await finish(tester);
  });

  testWidgets('short glass notices still dismiss on a vertical swipe', (
    tester,
  ) async {
    final context = await mountApp(tester);
    Snackly.info(
      context: context,
      title: 'Swipe to close',
      glassTheme: const SnacklyGlassTheme(),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.text('Swipe to close'), const Offset(0, -110));
    await tester.pumpAndSettle();
    expect(Snackly.isShowing, isFalse);
  });

  testWidgets('unconfigured glass follows the host colors', (tester) async {
    final context = await mountApp(tester);
    final colors = Theme.of(context).colorScheme;
    Snackly.show(
      context: context,
      message: 'Glass in the host theme',
      glassTheme: const SnacklyGlassTheme(blurSigma: 0),
    );
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text('Glass in the host theme'));
    expect(text.style?.color, colors.onSurface);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == colors.surface,
      ),
      findsWidgets,
    );
    await finish(tester);
  });

  test('glass preset text has contrast at the brighter or darker extreme', () {
    for (final (theme, backdrop, sheenOpacity) in [
      (
        SnacklyGlassTheme.noor,
        Colors.white,
        SnacklyGlassTheme.noor.sheenStartOpacity,
      ),
      (
        SnacklyGlassTheme.light,
        Colors.black,
        SnacklyGlassTheme.light.sheenEndOpacity,
      ),
    ]) {
      final backing = Color.alphaBlend(
        theme.surfaceColor!.withValues(alpha: theme.surfaceOpacity),
        backdrop,
      );
      final surface = Color.alphaBlend(
        theme.sheenColor.withValues(alpha: sheenOpacity),
        backing,
      );
      for (final color in [theme.textColor!, theme.secondaryTextColor!]) {
        final background = surface.computeLuminance();
        final foreground = color.computeLuminance();
        final ratio = background > foreground
            ? (background + .05) / (foreground + .05)
            : (foreground + .05) / (background + .05);
        expect(ratio, greaterThanOrEqualTo(4.5));
      }
    }
  });
}
