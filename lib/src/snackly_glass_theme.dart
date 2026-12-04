import 'package:flutter/widgets.dart';

/// Appearance of a snackbar using the glass style.
@immutable
class SnacklyGlassTheme {
  /// Creates a glass surface that uses the host colors where unspecified.
  const SnacklyGlassTheme({
    this.blurSigma = 22,
    this.borderRadius = 24,
    this.surfaceColor,
    this.surfaceOpacity = .86,
    this.sheenColor = const Color(0xFFFFFFFF),
    this.sheenStartOpacity = .105,
    this.sheenEndOpacity = .065,
    this.borderColor = const Color(0xFFFFFFFF),
    this.borderWidth = .75,
    this.borderTopOpacity = .29,
    this.borderBottomOpacity = .035,
    this.textColor,
    this.secondaryTextColor,
    this.accentColor,
    this.successColor,
    this.warningColor,
    this.errorColor,
    this.titleStyle,
    this.messageStyle,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.margin = const EdgeInsets.all(16),
    this.contentSpacing = 10,
    this.showIcon = true,
  }) : assert(blurSigma >= 0 && blurSigma < double.infinity),
       assert(borderRadius >= 0 && borderRadius < double.infinity),
       assert(surfaceOpacity >= 0 && surfaceOpacity <= 1),
       assert(sheenStartOpacity >= 0 && sheenStartOpacity <= 1),
       assert(sheenEndOpacity >= 0 && sheenEndOpacity <= 1),
       assert(borderWidth >= 0 && borderWidth < double.infinity),
       assert(borderTopOpacity >= 0 && borderTopOpacity <= 1),
       assert(borderBottomOpacity >= 0 && borderBottomOpacity <= 1),
       assert(contentSpacing >= 0 && contentSpacing < double.infinity);

  /// Noor's dark card material and palette, with a scrim for busy backgrounds.
  static const noor = SnacklyGlassTheme(
    surfaceColor: Color(0xFF080D0B),
    textColor: Color(0xFFE3EAE4),
    secondaryTextColor: Color(0xFFAAB8AF),
    accentColor: Color(0xFF7ADEBB),
    successColor: Color(0xFF2CC399),
    warningColor: Color(0xFFD2B274),
    errorColor: Color(0xFFF2ABA8),
  );

  /// Light glass adapted for Snackly, with a darker rim and foreground.
  static const light = SnacklyGlassTheme(
    surfaceColor: Color(0xFFF4FAF6),
    textColor: Color(0xFF162820),
    secondaryTextColor: Color(0xFF364C40),
    accentColor: Color(0xFF145C48),
    successColor: Color(0xFF087052),
    warningColor: Color(0xFF804600),
    errorColor: Color(0xFFA72630),
    borderColor: Color(0xFF2D6553),
    borderTopOpacity: .24,
    borderBottomOpacity: .09,
  );

  /// Standard deviation for backdrop blur. Zero uses an opaque surface.
  final double blurSigma;

  /// Corner radius in logical pixels.
  final double borderRadius;

  /// Color of the backing surface. Defaults to the host's surface color.
  final Color? surfaceColor;

  /// Opacity of the backing surface while blur is enabled.
  final double surfaceOpacity;

  /// Color of the diagonal highlight.
  final Color sheenColor;

  /// Highlight opacity in the top-right corner.
  final double sheenStartOpacity;

  /// Highlight opacity in the bottom-left corner.
  final double sheenEndOpacity;

  /// Base color of the vertical rim.
  final Color borderColor;

  /// Rim width in logical pixels. Zero hides the rim.
  final double borderWidth;

  /// Rim opacity at the top.
  final double borderTopOpacity;

  /// Rim opacity at the bottom.
  final double borderBottomOpacity;

  /// Main message color. Defaults to the host's on-surface color.
  final Color? textColor;

  /// Secondary color used for the optional title.
  final Color? secondaryTextColor;

  /// General icon and progress accent.
  final Color? accentColor;

  /// Success icon accent.
  final Color? successColor;

  /// Warning icon accent.
  final Color? warningColor;

  /// Error icon accent.
  final Color? errorColor;

  /// Typography for the optional title.
  final TextStyle? titleStyle;

  /// Typography for the primary message.
  final TextStyle? messageStyle;

  /// Insets inside the card.
  final EdgeInsetsGeometry padding;

  /// Insets between the card and the overlay's safe edges.
  final EdgeInsetsGeometry margin;

  /// Spacing between the icon, text and actions.
  final double contentSpacing;

  /// Whether to render an icon when no leading widget is supplied.
  final bool showIcon;

  /// Returns a copy with selected glass properties replaced.
  SnacklyGlassTheme copyWith({
    double? blurSigma,
    double? borderRadius,
    Color? surfaceColor,
    double? surfaceOpacity,
    Color? sheenColor,
    double? sheenStartOpacity,
    double? sheenEndOpacity,
    Color? borderColor,
    double? borderWidth,
    double? borderTopOpacity,
    double? borderBottomOpacity,
    Color? textColor,
    Color? secondaryTextColor,
    Color? accentColor,
    Color? successColor,
    Color? warningColor,
    Color? errorColor,
    TextStyle? titleStyle,
    TextStyle? messageStyle,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    double? contentSpacing,
    bool? showIcon,
  }) => SnacklyGlassTheme(
    blurSigma: blurSigma ?? this.blurSigma,
    borderRadius: borderRadius ?? this.borderRadius,
    surfaceColor: surfaceColor ?? this.surfaceColor,
    surfaceOpacity: surfaceOpacity ?? this.surfaceOpacity,
    sheenColor: sheenColor ?? this.sheenColor,
    sheenStartOpacity: sheenStartOpacity ?? this.sheenStartOpacity,
    sheenEndOpacity: sheenEndOpacity ?? this.sheenEndOpacity,
    borderColor: borderColor ?? this.borderColor,
    borderWidth: borderWidth ?? this.borderWidth,
    borderTopOpacity: borderTopOpacity ?? this.borderTopOpacity,
    borderBottomOpacity: borderBottomOpacity ?? this.borderBottomOpacity,
    textColor: textColor ?? this.textColor,
    secondaryTextColor: secondaryTextColor ?? this.secondaryTextColor,
    accentColor: accentColor ?? this.accentColor,
    successColor: successColor ?? this.successColor,
    warningColor: warningColor ?? this.warningColor,
    errorColor: errorColor ?? this.errorColor,
    titleStyle: titleStyle ?? this.titleStyle,
    messageStyle: messageStyle ?? this.messageStyle,
    padding: padding ?? this.padding,
    margin: margin ?? this.margin,
    contentSpacing: contentSpacing ?? this.contentSpacing,
    showIcon: showIcon ?? this.showIcon,
  );
}
