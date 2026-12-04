import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'snackly_glass_theme.dart';

class SnacklyGlassSurface extends StatelessWidget {
  const SnacklyGlassSurface({
    super.key,
    required this.theme,
    required this.radius,
    required this.color,
    required this.child,
    this.highlight,
  });

  final SnacklyGlassTheme theme;
  final double radius;
  final Color color;
  final Gradient? highlight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final opaque =
        theme.blurSigma == 0 ||
        (MediaQuery.maybeOf(context)?.highContrast ?? false);
    final corners = BorderRadius.circular(radius);
    final background = ColoredBox(
      color: color.withValues(alpha: opaque ? 1 : theme.surfaceOpacity),
      child: opaque
          ? const SizedBox.expand()
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient:
                    highlight ??
                    LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        theme.sheenColor.withValues(
                          alpha: theme.sheenStartOpacity,
                        ),
                        theme.sheenColor.withValues(
                          alpha: theme.sheenEndOpacity,
                        ),
                      ],
                    ),
              ),
              child: const SizedBox.expand(),
            ),
    );
    return ClipRRect(
      borderRadius: corners,
      child: CustomPaint(
        foregroundPainter: theme.borderWidth == 0
            ? null
            : _GlassRim(radius, theme),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: opaque
                    ? background
                    : BackdropFilter(
                        filter: ui.ImageFilter.blur(
                          sigmaX: theme.blurSigma,
                          sigmaY: theme.blurSigma,
                        ),
                        child: background,
                      ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _GlassRim extends CustomPainter {
  const _GlassRim(this.radius, this.theme);

  final double radius;
  final SnacklyGlassTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final width = theme.borderWidth;
    if (size.shortestSide <= width) return;
    final bounds = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          theme.borderColor.withValues(alpha: theme.borderTopOpacity),
          theme.borderColor.withValues(alpha: theme.borderBottomOpacity),
        ],
      ).createShader(bounds.outerRect);
    canvas.drawRRect(bounds, paint);
  }

  @override
  bool shouldRepaint(_GlassRim oldDelegate) =>
      radius != oldDelegate.radius ||
      theme.borderColor != oldDelegate.theme.borderColor ||
      theme.borderWidth != oldDelegate.theme.borderWidth ||
      theme.borderTopOpacity != oldDelegate.theme.borderTopOpacity ||
      theme.borderBottomOpacity != oldDelegate.theme.borderBottomOpacity;
}
