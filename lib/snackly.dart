import 'dart:async';
import 'dart:math' as math;

// Required to inherit Material themes and localizations on Flutter 3.32.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'src/snackly_glass_surface.dart';
import 'src/snackly_glass_theme.dart';

export 'src/snackly_glass_theme.dart';

part 'src/snackly_content.dart';

/// The intent of a notification and its default colors and icon.
enum SnackbarType { success, error, warning, info, loading, custom }

/// The edge of the overlay where the notification appears.
enum SnackbarPosition { top, bottom }

/// The decoration used to display the notification.
enum SnackbarStyle { filled, outlined, minimal, elevated }

/// Colors and decoration defaults for a notification type.
class SnacklyTheme {
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;
  final Color? actionColor;
  final Color? borderColor;
  final double? borderWidth;
  final List<BoxShadow>? shadows;
  final Gradient? gradient;

  /// Creates a theme for a notification type.
  const SnacklyTheme({
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.actionColor,
    this.borderColor,
    this.borderWidth,
    this.shadows,
    this.gradient,
  });
}

/// Application-wide defaults for subsequent notifications.
class SnacklyConfig {
  static Duration defaultDuration = const Duration(seconds: 4);
  static Duration shortDuration = const Duration(seconds: 2);
  static Duration longDuration = const Duration(seconds: 6);

  static String? defaultFontFamily;
  static bool enableHapticFeedback = true;
  static bool enableAutoHide = true;
  static bool showCloseButton = false;
  static bool enableSwipeToClose = true;
  static bool enableBounceAnimation = true;

  static double defaultBorderRadius = 16.0;
  static EdgeInsets defaultMargin = const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 16,
  );
  static EdgeInsets defaultPadding = const EdgeInsets.all(20);

  static SnackbarPosition defaultPosition = SnackbarPosition.bottom;
  static SnackbarStyle defaultStyle = SnackbarStyle.filled;

  /// The default themes for built-in notification types.
  static const Map<SnackbarType, SnacklyTheme> themes = {
    SnackbarType.success: SnacklyTheme(
      backgroundColor: Color(0xFF087052),
      textColor: Colors.white,
      iconColor: Colors.white,
      shadows: [
        BoxShadow(
          color: Color(0x4010B981),
          offset: Offset(0, 8),
          blurRadius: 16,
          spreadRadius: 0,
        ),
      ],
    ),
    SnackbarType.error: SnacklyTheme(
      backgroundColor: Color(0xFFB42332),
      textColor: Colors.white,
      iconColor: Colors.white,
      shadows: [
        BoxShadow(
          color: Color(0x40EF4444),
          offset: Offset(0, 8),
          blurRadius: 16,
          spreadRadius: 0,
        ),
      ],
    ),
    SnackbarType.warning: SnacklyTheme(
      backgroundColor: Color(0xFF8A4B08),
      textColor: Colors.white,
      iconColor: Colors.white,
      shadows: [
        BoxShadow(
          color: Color(0x40F59E0B),
          offset: Offset(0, 8),
          blurRadius: 16,
          spreadRadius: 0,
        ),
      ],
    ),
    SnackbarType.info: SnacklyTheme(
      backgroundColor: Color(0xFF1D56A6),
      textColor: Colors.white,
      iconColor: Colors.white,
      shadows: [
        BoxShadow(
          color: Color(0x403B82F6),
          offset: Offset(0, 8),
          blurRadius: 16,
          spreadRadius: 0,
        ),
      ],
    ),
    SnackbarType.loading: SnacklyTheme(
      backgroundColor: Color(0xFF505B6C),
      textColor: Colors.white,
      iconColor: Colors.white,
      shadows: [
        BoxShadow(
          color: Color(0x406B7280),
          offset: Offset(0, 8),
          blurRadius: 16,
          spreadRadius: 0,
        ),
      ],
    ),
  };
}

/// Shows one notification at a time in a Flutter overlay.
class Snackly {
  static _SnackbarPresentation? _current;

  /// Whether Snackly currently has a notification in an overlay.
  static bool get isShowing => _current != null;

  /// Shows a success notification.
  static void success({
    required BuildContext context,
    required String title,
    String? message,
    Duration? duration,
    SnackbarPosition? position,
    SnackbarStyle? style,
    VoidCallback? onTap,
    String? actionLabel,
    VoidCallback? onActionPressed,
    bool? showCloseButton,
    TextDirection? textDirection,
    SnacklyGlassTheme? glassTheme,
  }) {
    show(
      context: context,
      title: title,
      message: message ?? '',
      type: SnackbarType.success,
      duration: duration,
      position: position,
      style: style,
      onTap: onTap,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
      showCloseButton: showCloseButton,
      textDirection: textDirection,
      glassTheme: glassTheme,
    );
  }

  /// Shows an error with the long duration and a close button by default.
  static void error({
    required BuildContext context,
    required String title,
    String? message,
    Duration? duration,
    SnackbarPosition? position,
    SnackbarStyle? style,
    VoidCallback? onTap,
    String? actionLabel,
    VoidCallback? onActionPressed,
    bool showCloseButton = true,
    TextDirection? textDirection,
    SnacklyGlassTheme? glassTheme,
  }) {
    show(
      context: context,
      title: title,
      message: message ?? '',
      type: SnackbarType.error,
      duration: duration ?? SnacklyConfig.longDuration,
      position: position,
      style: style,
      onTap: onTap,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
      showCloseButton: showCloseButton,
      textDirection: textDirection,
      glassTheme: glassTheme,
    );
  }

  /// Shows a warning notification.
  static void warning({
    required BuildContext context,
    required String title,
    String? message,
    Duration? duration,
    SnackbarPosition? position,
    SnackbarStyle? style,
    VoidCallback? onTap,
    String? actionLabel,
    VoidCallback? onActionPressed,
    bool? showCloseButton,
    TextDirection? textDirection,
    SnacklyGlassTheme? glassTheme,
  }) {
    show(
      context: context,
      title: title,
      message: message ?? '',
      type: SnackbarType.warning,
      duration: duration,
      position: position,
      style: style,
      onTap: onTap,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
      showCloseButton: showCloseButton,
      textDirection: textDirection,
      glassTheme: glassTheme,
    );
  }

  /// Shows an informational notification.
  static void info({
    required BuildContext context,
    required String title,
    String? message,
    Duration? duration,
    SnackbarPosition? position,
    SnackbarStyle? style,
    VoidCallback? onTap,
    String? actionLabel,
    VoidCallback? onActionPressed,
    bool? showCloseButton,
    TextDirection? textDirection,
    SnacklyGlassTheme? glassTheme,
  }) {
    show(
      context: context,
      title: title,
      message: message ?? '',
      type: SnackbarType.info,
      duration: duration,
      position: position,
      style: style,
      onTap: onTap,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
      showCloseButton: showCloseButton,
      textDirection: textDirection,
      glassTheme: glassTheme,
    );
  }

  /// Shows a loading notification that stays visible until dismissed.
  ///
  /// Use [progressValue] between zero and one for a determinate progress bar.
  /// When [showProgressIndicator] is false, neither indicator is displayed.
  static void loading({
    required BuildContext context,
    required String title,
    String? message,
    SnackbarStyle? style,
    bool showProgressIndicator = true,
    double? progressValue,
    VoidCallback? onTap,
    bool? showCloseButton,
    TextDirection? textDirection,
    SnacklyGlassTheme? glassTheme,
  }) {
    show(
      context: context,
      title: title,
      message: message ?? '',
      type: SnackbarType.loading,
      style: style,
      showProgressIndicator: showProgressIndicator,
      progressValue: progressValue,
      onTap: onTap,
      showCloseButton: showCloseButton,
      textDirection: textDirection,
      glassTheme: glassTheme,
    );
  }

  /// Immediately dismisses the current notification.
  static void hide() {
    _current?.remove();
  }

  /// Shows a customized notification, replacing the current one.
  ///
  /// Pass [glassTheme] to select the glass surface. Glass allows a message
  /// without a title. [textDirection] can override the caller's direction.
  ///
  /// Uses the nearest overlay and inherits the caller's text direction.
  /// Calls with an unmounted context or without an overlay are ignored.
  static void show({
    required BuildContext context,
    String title = '',
    required String message,
    SnackbarType type = SnackbarType.info,
    SnackbarPosition? position,
    SnackbarStyle? style,
    Duration? duration,
    IconData? icon,
    Color? backgroundColor,
    Color? textColor,
    Color? iconColor,
    String? fontFamily,
    double? fontSize,
    double? titleFontSize,
    FontWeight? fontWeight,
    FontWeight? titleFontWeight,
    double? borderRadius,
    EdgeInsets? margin,
    EdgeInsets? padding,
    bool showProgressIndicator = false,
    double? progressValue,
    VoidCallback? onTap,
    String? actionLabel,
    VoidCallback? onActionPressed,
    Color? actionColor,
    List<BoxShadow>? boxShadows,
    bool enableHapticFeedback = true,
    Gradient? backgroundGradient,
    bool? showCloseButton,
    Widget? customIcon,
    Widget? leading,
    Widget? trailing,
    TextDirection? textDirection,
    String? closeButtonLabel,
    SnacklyGlassTheme? glassTheme,
  }) {
    if (!context.mounted) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final effectivePosition = position ?? SnacklyConfig.defaultPosition;
    final effectiveStyle = style ?? SnacklyConfig.defaultStyle;
    final glass = glassTheme;
    final direction =
        textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;
    final effectiveDuration = duration ?? SnacklyConfig.defaultDuration;
    final effectiveFontFamily = fontFamily ?? SnacklyConfig.defaultFontFamily;
    final effectiveBorderRadius =
        borderRadius ??
        glass?.borderRadius ??
        SnacklyConfig.defaultBorderRadius;
    final effectiveMargin =
        margin ??
        glass?.margin.resolve(direction) ??
        SnacklyConfig.defaultMargin;
    final effectivePadding =
        padding ??
        glass?.padding.resolve(direction) ??
        SnacklyConfig.defaultPadding;

    final theme =
        SnacklyConfig.themes[type] ?? SnacklyConfig.themes[SnackbarType.info]!;
    final closeButton = showCloseButton ?? SnacklyConfig.showCloseButton;
    final hasAction = actionLabel != null && onActionPressed != null;
    final isAccessible =
        MediaQuery.maybeOf(context)?.accessibleNavigation ?? false;
    final autoHide =
        SnacklyConfig.enableAutoHide &&
        type != SnackbarType.loading &&
        !(isAccessible && (hasAction || closeButton || onTap != null));
    final dismissLabel =
        closeButtonLabel ??
        Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        )?.closeButtonTooltip ??
        'Close';
    final themes = InheritedTheme.capture(from: context, to: overlay.context);
    final enableBounce = SnacklyConfig.enableBounceAnimation;
    final enableSwipe = SnacklyConfig.enableSwipeToClose;
    final validProgress = progressValue?.isFinite ?? false
        ? progressValue!.clamp(0.0, 1.0).toDouble()
        : null;

    hide();
    late final _SnackbarPresentation presentation;
    presentation = _SnackbarPresentation(
      onRemove: () {
        if (identical(_current, presentation)) _current = null;
      },
      builder: (context) => _SnackbarWidget(
        title: title,
        message: message,
        type: type,
        theme: theme,
        style: effectiveStyle,
        glassTheme: glass,
        position: effectivePosition,
        duration: effectiveDuration,
        icon: icon ?? _defaultIcon(type),
        customIcon: customIcon,
        backgroundColor: backgroundColor,
        textColor: textColor,
        iconColor: iconColor,
        fontFamily: effectiveFontFamily,
        fontSize: fontSize,
        titleFontSize: titleFontSize,
        fontWeight: fontWeight,
        titleFontWeight: titleFontWeight,
        borderRadius: effectiveBorderRadius,
        margin: effectiveMargin,
        padding: effectivePadding,
        showProgressIndicator: showProgressIndicator,
        progressValue: validProgress,
        onTap: onTap,
        actionLabel: actionLabel,
        onActionPressed: onActionPressed,
        actionColor: actionColor,
        boxShadows: boxShadows,
        backgroundGradient: backgroundGradient,
        showCloseButton: closeButton,
        leading: leading,
        trailing: trailing,
        textDirection: direction,
        closeButtonLabel: dismissLabel,
        themes: themes,
        enableBounce: enableBounce,
        enableSwipe: enableSwipe,
        autoHide: autoHide,
        onDismiss: presentation.remove,
      ),
    );
    overlay.insert(presentation.entry);
    _current = presentation;
    if (autoHide) presentation.startTimer(effectiveDuration);
    if (enableHapticFeedback && SnacklyConfig.enableHapticFeedback) {
      unawaited(_performHapticFeedback(type));
    }
  }

  static IconData _defaultIcon(SnackbarType type) => switch (type) {
    SnackbarType.success => Icons.check_circle_rounded,
    SnackbarType.error => Icons.error_rounded,
    SnackbarType.warning => Icons.warning_rounded,
    SnackbarType.info => Icons.info_rounded,
    SnackbarType.loading => Icons.hourglass_empty_rounded,
    SnackbarType.custom => Icons.notifications_rounded,
  };

  static Future<void> _performHapticFeedback(SnackbarType type) async {
    try {
      await switch (type) {
        SnackbarType.success ||
        SnackbarType.info => HapticFeedback.lightImpact(),
        SnackbarType.warning => HapticFeedback.mediumImpact(),
        SnackbarType.error => HapticFeedback.heavyImpact(),
        SnackbarType.loading ||
        SnackbarType.custom => HapticFeedback.selectionClick(),
      };
    } on PlatformException {
      // A device can reject haptics without affecting the notification.
    }
  }
}

class _SnackbarPresentation {
  final OverlayEntry entry;
  final VoidCallback onRemove;
  Timer? _timer;
  bool _removed = false;
  bool _wasMounted = false;

  _SnackbarPresentation({
    required WidgetBuilder builder,
    required this.onRemove,
  }) : entry = OverlayEntry(builder: builder) {
    entry.addListener(_handleMountChange);
  }

  void startTimer(Duration duration) {
    _timer = Timer(duration, remove);
  }

  void _handleMountChange() {
    if (entry.mounted) {
      _wasMounted = true;
    } else if (_wasMounted) {
      // Let the overlay finish unmounting its descendants before removal.
      scheduleMicrotask(() {
        if (!entry.mounted) remove();
      });
    }
  }

  void remove() {
    if (_removed) return;
    _removed = true;
    _timer?.cancel();
    entry.removeListener(_handleMountChange);
    entry.remove();
    entry.dispose();
    onRemove();
  }
}

class _SnackbarWidget extends StatefulWidget {
  final String title;
  final String message;
  final SnackbarType type;
  final SnacklyTheme theme;
  final SnackbarStyle style;
  final SnacklyGlassTheme? glassTheme;
  final SnackbarPosition position;
  final Duration duration;
  final IconData? icon;
  final Widget? customIcon;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;
  final String? fontFamily;
  final double? fontSize;
  final double? titleFontSize;
  final FontWeight? fontWeight;
  final FontWeight? titleFontWeight;
  final double borderRadius;
  final EdgeInsets margin;
  final EdgeInsets padding;
  final bool showProgressIndicator;
  final double? progressValue;
  final VoidCallback? onTap;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final Color? actionColor;
  final List<BoxShadow>? boxShadows;
  final Gradient? backgroundGradient;
  final bool showCloseButton;
  final Widget? leading;
  final Widget? trailing;
  final TextDirection textDirection;
  final String closeButtonLabel;
  final CapturedThemes themes;
  final bool enableBounce;
  final bool enableSwipe;
  final bool autoHide;
  final VoidCallback onDismiss;

  const _SnackbarWidget({
    required this.title,
    required this.message,
    required this.type,
    required this.theme,
    required this.style,
    required this.glassTheme,
    required this.position,
    required this.duration,
    required this.borderRadius,
    required this.margin,
    required this.padding,
    required this.showProgressIndicator,
    required this.showCloseButton,
    required this.textDirection,
    required this.closeButtonLabel,
    required this.themes,
    required this.enableBounce,
    required this.enableSwipe,
    required this.autoHide,
    required this.onDismiss,
    this.icon,
    this.customIcon,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.fontFamily,
    this.fontSize,
    this.titleFontSize,
    this.fontWeight,
    this.titleFontWeight,
    this.progressValue,
    this.onTap,
    this.actionLabel,
    this.onActionPressed,
    this.actionColor,
    this.boxShadows,
    this.backgroundGradient,
    this.leading,
    this.trailing,
  });

  @override
  State<_SnackbarWidget> createState() => _SnackbarWidgetState();
}

class _SnackbarWidgetState extends State<_SnackbarWidget>
    with TickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    duration: const Duration(milliseconds: 500),
    reverseDuration: const Duration(milliseconds: 180),
    vsync: this,
  );
  AnimationController? _countdown;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  bool _closing = false;
  double _dragDistance = 0;

  bool get _reduceMotion =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  @override
  void initState() {
    super.initState();
    final curve = widget.enableBounce ? Curves.elasticOut : Curves.easeOut;
    final start = widget.position == SnackbarPosition.top
        ? const Offset(0, -1)
        : const Offset(0, 1);
    _slide = Tween(
      begin: start,
      end: Offset.zero,
    ).chain(CurveTween(curve: curve)).animate(_motion);
    _fade = CurveTween(curve: Curves.easeIn).animate(_motion);
    _scale = Tween(
      begin: 0.8,
      end: 1.0,
    ).chain(CurveTween(curve: curve)).animate(_motion);

    if (widget.autoHide &&
        widget.showProgressIndicator &&
        widget.progressValue == null) {
      _countdown = AnimationController(
        duration: widget.duration,
        vsync: this,
        animationBehavior: AnimationBehavior.preserve,
      )..forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion) {
      _motion.value = 1;
      if (_closing) scheduleMicrotask(widget.onDismiss);
    } else if (_motion.isDismissed && !_closing) {
      _motion.forward();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    _countdown?.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (_closing) return;
    _closing = true;
    if (!_reduceMotion) {
      try {
        await _motion.reverse().orCancel;
      } on TickerCanceled {
        return;
      }
    }
    widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context) ?? const MediaQueryData();
    final safe = media.padding;
    final atTop = widget.position == SnackbarPosition.top;
    final glass = widget.glassTheme != null;
    return Positioned(
      top: atTop || glass ? safe.top + widget.margin.top : null,
      bottom: !atTop || glass
          ? math.max(safe.bottom, media.viewInsets.bottom) +
                widget.margin.bottom
          : null,
      left: safe.left + widget.margin.left,
      right: safe.right + widget.margin.right,
      child: Align(
        alignment: glass
            ? (atTop ? Alignment.topCenter : Alignment.bottomCenter)
            : Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Directionality(
                  textDirection: widget.textDirection,
                  child: widget.themes.wrap(
                    Builder(
                      builder: (context) {
                        if (glass) return _buildSnackbar(context);
                        return Material(
                          color: Colors.transparent,
                          child: _buildSnackbar(context),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSnackbar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final glass = widget.glassTheme;
    final filled =
        glass == null &&
        (widget.style == SnackbarStyle.filled ||
            widget.style == SnackbarStyle.elevated);
    final accent =
        widget.backgroundColor ??
        widget.theme.backgroundColor ??
        colors.primary;
    final background = glass == null
        ? (filled ? accent : colors.surface)
        : widget.backgroundColor ?? glass.surfaceColor ?? colors.surface;
    final textColor =
        widget.textColor ??
        glass?.textColor ??
        (filled ? widget.theme.textColor ?? Colors.white : colors.onSurface);
    final glassAccent = switch (widget.type) {
      SnackbarType.success => glass?.successColor,
      SnackbarType.warning => glass?.warningColor,
      SnackbarType.error => glass?.errorColor,
      _ => null,
    };
    final iconColor =
        widget.iconColor ??
        glassAccent ??
        glass?.accentColor ??
        (glass == null ? null : colors.primary) ??
        (filled ? widget.theme.iconColor ?? textColor : textColor);
    final countdown = _countdown;
    final progress = widget.progressValue;
    final bottomProgress =
        widget.type != SnackbarType.loading &&
        widget.showProgressIndicator &&
        (progress != null || countdown != null);

    final content = Padding(
      padding: widget.padding,
      child: _SnackbarContent(
        notification: widget,
        textColor: textColor,
        iconColor: iconColor,
        onDismiss: _dismiss,
      ),
    );
    final body = Stack(
      children: [
        content,
        if (bottomProgress)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: progress != null
                ? _progressBar(progress, textColor, 3)
                : ExcludeSemantics(
                    child: AnimatedBuilder(
                      animation: countdown!,
                      builder: (context, child) =>
                          _progressBar(1 - countdown.value, textColor, 3),
                    ),
                  ),
          ),
      ],
    );
    return GestureDetector(
      onTap: widget.onTap,
      onVerticalDragStart: widget.enableSwipe ? (_) => _dragDistance = 0 : null,
      onVerticalDragUpdate: widget.enableSwipe
          ? (details) => _dragDistance += details.primaryDelta ?? 0
          : null,
      onVerticalDragEnd: widget.enableSwipe
          ? (_) {
              if (_dragDistance.abs() >= 32) unawaited(_dismiss());
            }
          : null,
      child: glass == null
          ? DecoratedBox(
              decoration: _decoration(background, accent),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: body,
              ),
            )
          : SnacklyGlassSurface(
              theme: glass,
              radius: widget.borderRadius,
              color: background,
              highlight: widget.backgroundGradient,
              child: Material(type: MaterialType.transparency, child: body),
            ),
    );
  }

  BoxDecoration _decoration(Color background, Color accent) {
    final radius = BorderRadius.circular(widget.borderRadius);
    switch (widget.style) {
      case SnackbarStyle.filled:
        return BoxDecoration(
          color: background,
          gradient: widget.backgroundGradient ?? widget.theme.gradient,
          borderRadius: radius,
          boxShadow: widget.boxShadows ?? widget.theme.shadows,
        );
      case SnackbarStyle.outlined:
        return BoxDecoration(
          color: background,
          border: Border.all(
            color: widget.theme.borderColor ?? accent,
            width: widget.theme.borderWidth ?? 2,
          ),
          borderRadius: radius,
          boxShadow: widget.boxShadows,
        );
      case SnackbarStyle.minimal:
        return BoxDecoration(
          color: Color.alphaBlend(accent.withValues(alpha: 0.06), background),
          borderRadius: radius,
        );
      case SnackbarStyle.elevated:
        return BoxDecoration(
          color: background,
          gradient: widget.backgroundGradient ?? widget.theme.gradient,
          borderRadius: radius,
          boxShadow:
              widget.boxShadows ??
              const [
                BoxShadow(
                  color: Color(0x4D000000),
                  offset: Offset(0, 16),
                  blurRadius: 24,
                ),
              ],
        );
    }
  }
}
