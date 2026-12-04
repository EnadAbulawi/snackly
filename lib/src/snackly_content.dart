part of '../snackly.dart';

class _SnackbarContent extends StatelessWidget {
  const _SnackbarContent({
    required this.notification,
    required this.textColor,
    required this.iconColor,
    required this.onDismiss,
  });

  final _SnackbarWidget notification;
  final Color textColor;
  final Color iconColor;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final glass = notification.glassTheme;
    final onAction = notification.onActionPressed;
    final actionLabel = notification.actionLabel;
    final action = actionLabel == null || onAction == null
        ? null
        : _SnackbarAction(
            label: actionLabel,
            onPressed: onAction,
            textColor: textColor,
            actionColor:
                notification.actionColor ?? notification.theme.actionColor,
          );
    final leading = notification.leading ?? _buildIcon();
    final trailing = notification.trailing;
    final close = notification.showCloseButton
        ? _SnackbarClose(
            label: notification.closeButtonLabel,
            color: glass == null ? iconColor : textColor,
            onPressed: onDismiss,
          )
        : null;
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    final gap = glass?.contentSpacing ?? 12.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final inlineAction = action != null && width >= 400 && !largeText;
        // Constrain custom spacing on very small surfaces to leave text room.
        final inlineGap = glass == null ? gap : math.min(gap, width * 0.05);
        final text = _buildTextContent();
        final row = Row(
          crossAxisAlignment: glass == null
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            if (leading != null && width >= 120) ...[
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width * 0.25),
                child: leading,
              ),
              SizedBox(width: inlineGap),
            ],
            Expanded(
              child: glass == null
                  ? text
                  : SingleChildScrollView(primary: false, child: text),
            ),
            if (inlineAction) ...[
              SizedBox(width: inlineGap),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width * 0.35),
                child: action,
              ),
            ],
            if (close != null && width >= 120) close,
            if (trailing != null && width >= 200) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width * 0.20),
                child: trailing,
              ),
            ],
          ],
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (glass == null) row else Flexible(child: row),
            if (action != null && !inlineAction)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: EdgeInsets.only(top: glass?.contentSpacing ?? 8),
                  child: action,
                ),
              ),
            if (trailing != null && width < 200) trailing,
            if (close != null && width < 120)
              Align(alignment: AlignmentDirectional.centerEnd, child: close),
          ],
        );
      },
    );
  }

  Widget? _buildIcon() {
    if (notification.glassTheme?.showIcon == false) return null;
    final Widget icon;
    if (notification.customIcon case final custom?) {
      icon = custom;
    } else if (notification.type == SnackbarType.loading &&
        notification.showProgressIndicator &&
        notification.progressValue == null) {
      icon = ExcludeSemantics(
        child: SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: iconColor),
        ),
      );
    } else if (notification.icon case final data?) {
      icon = Icon(data, color: iconColor, size: 24);
    } else {
      return null;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(padding: const EdgeInsets.all(8), child: icon),
    );
  }

  Widget _buildTextContent() {
    final glass = notification.glassTheme;
    final progress = notification.progressValue;
    final hasTitle = notification.title.isNotEmpty;
    final hasMessage = notification.message.isNotEmpty;
    final titleStyle =
        TextStyle(
              fontSize: glass == null ? 16 : 14,
              color: hasMessage
                  ? glass?.secondaryTextColor ?? textColor
                  : textColor,
              fontWeight: FontWeight.w600,
              fontFamily: notification.fontFamily,
              height: 1.2,
            )
            .merge(glass?.titleStyle)
            .copyWith(
              fontSize: notification.titleFontSize,
              fontWeight: notification.titleFontWeight,
              color: notification.textColor,
            );
    final messageStyle =
        TextStyle(
              fontSize: glass == null ? 14 : 15,
              color: textColor,
              fontWeight: glass == null ? FontWeight.normal : FontWeight.w500,
              fontFamily: notification.fontFamily,
              height: glass == null ? 1.3 : 1.4,
            )
            .merge(glass?.messageStyle)
            .copyWith(
              fontSize: notification.fontSize,
              fontWeight: notification.fontWeight,
              color: notification.textColor,
            );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasTitle)
                Text(
                  notification.title,
                  style: titleStyle,
                  maxLines: glass == null ? 2 : null,
                  overflow: glass == null
                      ? TextOverflow.ellipsis
                      : TextOverflow.clip,
                ),
              if (hasMessage) ...[
                if (hasTitle) const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: messageStyle,
                  maxLines: glass == null ? 3 : null,
                  overflow: glass == null
                      ? TextOverflow.ellipsis
                      : TextOverflow.clip,
                ),
              ],
            ],
          ),
        ),
        if (notification.showProgressIndicator &&
            notification.type == SnackbarType.loading &&
            progress != null) ...[
          const SizedBox(height: 12),
          _progressBar(progress, glass == null ? textColor : iconColor, 4),
        ],
      ],
    );
  }
}

Widget _progressBar(double progress, Color color, double height) {
  return LinearProgressIndicator(
    value: progress,
    backgroundColor: color.withValues(alpha: 0.2),
    color: color,
    minHeight: height,
  );
}

class _SnackbarAction extends StatelessWidget {
  const _SnackbarAction({
    required this.label,
    required this.onPressed,
    required this.textColor,
    required this.actionColor,
  });

  final String label;
  final VoidCallback onPressed;
  final Color textColor;
  final Color? actionColor;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: actionColor ?? textColor,
        backgroundColor: textColor.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        minimumSize: const Size(48, 48),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      child: Text(
        label,
        softWrap: true,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SnackbarClose extends StatelessWidget {
  const _SnackbarClose({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.close, size: 20),
      color: color,
      tooltip: label,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    );
  }
}
