import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snackly/snackly.dart';

Future<BuildContext> mountApp(
  WidgetTester tester, {
  double keyboard = 0,
  TextDirection direction = TextDirection.ltr,
  bool accessibleNavigation = false,
  bool disableAnimations = false,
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
}
