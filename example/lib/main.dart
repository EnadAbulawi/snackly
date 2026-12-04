// The playground runs on the same SDK range as Snackly.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:snackly/snackly.dart';

void main() => runApp(const SnacklyExample());

ThemeData _theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6848D4),
      brightness: brightness,
    ),
    scaffoldBackgroundColor: dark
        ? const Color(0xFF171528)
        : const Color(0xFFF5F3FA),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}

class SnacklyExample extends StatefulWidget {
  const SnacklyExample({super.key});

  @override
  State<SnacklyExample> createState() => _SnacklyExampleState();
}

class _SnacklyExampleState extends State<SnacklyExample> {
  bool _arabic = false;
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Snackly Playground',
      locale: Locale(_arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      // ignore: deprecated_member_use
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: _Playground(
        onLanguage: () {
          Snackly.hide();
          setState(() => _arabic = !_arabic);
        },
        onTheme: () => setState(() => _dark = !_dark),
      ),
    );
  }
}

class _Playground extends StatefulWidget {
  const _Playground({required this.onLanguage, required this.onTheme});

  final VoidCallback onLanguage;
  final VoidCallback onTheme;

  @override
  State<_Playground> createState() => _PlaygroundState();
}

enum _PreviewStyle { filled, outlined, minimal, elevated, glass }

enum _PreviewBackground { noor, light, photo }

class _PlaygroundState extends State<_Playground> {
  final _anchor = GlobalKey();
  final _previewPanel = GlobalKey();
  late final OverlayEntry _workspace;

  SnackbarType _type = SnackbarType.success;
  _PreviewStyle _style = _PreviewStyle.filled;
  SnackbarPosition _position = SnackbarPosition.bottom;
  _PreviewBackground _background = _PreviewBackground.noor;
  bool _opaqueGlass = false;
  bool _customGlass = false;

  @override
  void initState() {
    super.initState();
    _workspace = OverlayEntry(builder: _buildWorkspace);
  }

  @override
  void dispose() {
    _workspace.remove();
    _workspace.dispose();
    super.dispose();
  }

  String _copy(BuildContext context, String english, String arabic) =>
      Localizations.localeOf(context).languageCode == 'ar' ? arabic : english;

  void _show({SnackbarType? type, String? savedName, bool reveal = false}) {
    final context = _anchor.currentContext;
    if (context == null) return;
    final notice = type ?? _type;
    final (title, message) = switch (notice) {
      SnackbarType.success => (
        _copy(context, 'Changes saved', 'تم حفظ التغييرات'),
        savedName ??
            _copy(context, 'Your project is up to date.', 'مشروعك محدّث الآن.'),
      ),
      SnackbarType.error => (
        _copy(context, 'Upload failed', 'تعذّر الرفع'),
        _copy(
          context,
          'Check your connection and try again.',
          _style == _PreviewStyle.glass
              ? 'تحقّق من اتصالك بالإنترنت ثم أعد محاولة رفع الملفات. تبقى الملفات المحفوظة في مساحة العمل متاحة حتى تتمكّن من المتابعة.'
              : 'تحقّق من الاتصال وحاول مرة أخرى.',
        ),
      ),
      SnackbarType.warning => (
        _copy(context, 'Storage almost full', 'مساحة التخزين على وشك الامتلاء'),
        _copy(
          context,
          'Free up some space to keep working.',
          'حرّر بعض المساحة لمتابعة العمل.',
        ),
      ),
      SnackbarType.info || SnackbarType.custom => (
        _copy(context, 'Update available', 'يتوفّر تحديث'),
        _copy(
          context,
          'Your workspace has a new version.',
          'يتوفّر إصدار جديد لمساحة عملك.',
        ),
      ),
      SnackbarType.loading => (
        _copy(context, 'Uploading files', 'جارٍ رفع الملفات'),
        _copy(context, '45% complete', 'اكتمل ٤٥٪ من الرفع'),
      ),
    };
    Snackly.show(
      context: context,
      title: title,
      message: message,
      type: notice,
      style: switch (_style) {
        _PreviewStyle.filled || _PreviewStyle.glass => SnackbarStyle.filled,
        _PreviewStyle.outlined => SnackbarStyle.outlined,
        _PreviewStyle.minimal => SnackbarStyle.minimal,
        _PreviewStyle.elevated => SnackbarStyle.elevated,
      },
      glassTheme: _style == _PreviewStyle.glass ? _glassTheme() : null,
      textDirection: Directionality.of(context),
      position: _position,
      duration: const Duration(seconds: 8),
      showCloseButton: true,
      showProgressIndicator: notice == SnackbarType.loading,
      progressValue: notice == SnackbarType.loading ? 0.45 : null,
      actionLabel: notice == SnackbarType.error
          ? _copy(context, 'Retry', 'إعادة المحاولة')
          : null,
      onActionPressed: notice == SnackbarType.error
          ? () => _show(type: SnackbarType.loading)
          : null,
    );
    final panelContext = _previewPanel.currentContext;
    if (reveal &&
        panelContext != null &&
        MediaQuery.sizeOf(context).width < 880) {
      Scrollable.ensureVisible(
        panelContext,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  SnacklyGlassTheme _glassTheme() {
    var theme = _background == _PreviewBackground.light
        ? SnacklyGlassTheme.light
        : SnacklyGlassTheme.noor;
    if (_customGlass) {
      theme = theme.copyWith(
        surfaceColor: const Color(0xFF211838),
        borderColor: const Color(0xFFD9C2FF),
        textColor: const Color(0xFFF5EDFF),
        secondaryTextColor: const Color(0xFFD9C2FF),
        accentColor: const Color(0xFFC5A9FF),
        successColor: const Color(0xFFC5A9FF),
      );
    }
    return _opaqueGlass ? theme.copyWith(blurSigma: 0) : theme;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: colors.onPrimary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Snackly',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onLanguage,
                        child: Text(arabic ? 'English' : 'العربية'),
                      ),
                      IconButton(
                        tooltip: dark
                            ? _copy(context, 'Light theme', 'المظهر الفاتح')
                            : _copy(context, 'Dark theme', 'المظهر الداكن'),
                        onPressed: widget.onTheme,
                        icon: Icon(
                          dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 34),
                  Text(
                    _copy(
                      context,
                      'Snackbar playground',
                      'مساحة تجربة الإشعارات',
                    ),
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: arabic ? null : -0.9,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _copy(
                      context,
                      'Choose a message and try it in a live Flutter overlay.',
                      'اختر الرسالة وجرّبها مباشرةً داخل واجهة Flutter.',
                    ),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final controls = _buildControls(context);
                      final preview = _buildPreview(context);
                      if (constraints.maxWidth < 820) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            preview,
                            const SizedBox(height: 16),
                            controls,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 360, child: controls),
                          const SizedBox(width: 18),
                          Expanded(child: preview),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final typeLabels = <SnackbarType, (IconData, String)>{
      SnackbarType.success: (
        Icons.check_circle_outline,
        _copy(context, 'Success', 'نجاح'),
      ),
      SnackbarType.error: (Icons.error_outline, _copy(context, 'Error', 'خطأ')),
      SnackbarType.warning: (
        Icons.warning_amber_rounded,
        _copy(context, 'Warning', 'تحذير'),
      ),
      SnackbarType.info: (Icons.info_outline, _copy(context, 'Info', 'معلومة')),
      SnackbarType.loading: (
        Icons.timelapse_rounded,
        _copy(context, 'Loading', 'تحميل'),
      ),
    };
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _copy(context, 'Notification', 'الإشعار'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 6,
            children: [
              for (final entry in typeLabels.entries)
                ChoiceChip(
                  avatar: Icon(entry.value.$1, size: 17),
                  label: Text(entry.value.$2),
                  selected: _type == entry.key,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _type = entry.key),
                ),
            ],
          ),
          const SizedBox(height: 20),
          DropdownMenu<_PreviewStyle>(
            key: ValueKey(Localizations.localeOf(context)),
            initialSelection: _style,
            expandedInsets: EdgeInsets.zero,
            label: Text(_copy(context, 'Style', 'النمط')),
            dropdownMenuEntries: [
              DropdownMenuEntry(
                value: _PreviewStyle.filled,
                label: _copy(context, 'Filled', 'ممتلئ'),
              ),
              DropdownMenuEntry(
                value: _PreviewStyle.outlined,
                label: _copy(context, 'Outlined', 'محدّد'),
              ),
              DropdownMenuEntry(
                value: _PreviewStyle.minimal,
                label: _copy(context, 'Minimal', 'بسيط'),
              ),
              DropdownMenuEntry(
                value: _PreviewStyle.elevated,
                label: _copy(context, 'Elevated', 'بارز'),
              ),
              DropdownMenuEntry(
                value: _PreviewStyle.glass,
                label: _copy(context, 'Glass', 'زجاجي'),
              ),
            ],
            onSelected: (style) {
              if (style == null) return;
              setState(() => _style = style);
              _workspace.markNeedsBuild();
            },
          ),
          const SizedBox(height: 15),
          Text(
            _copy(context, 'Placement', 'الموضع'),
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 6),
          SegmentedButton<SnackbarPosition>(
            segments: [
              ButtonSegment(
                value: SnackbarPosition.top,
                label: Text(_copy(context, 'Top', 'الأعلى')),
                icon: const Icon(Icons.vertical_align_top_rounded, size: 18),
              ),
              ButtonSegment(
                value: SnackbarPosition.bottom,
                label: Text(_copy(context, 'Bottom', 'الأسفل')),
                icon: const Icon(Icons.vertical_align_bottom_rounded, size: 18),
              ),
            ],
            showSelectedIcon: false,
            selected: {_position},
            onSelectionChanged: (selection) =>
                setState(() => _position = selection.single),
          ),
          if (_style == _PreviewStyle.glass) ...[
            const SizedBox(height: 16),
            Text(
              _copy(context, 'Preview backdrop', 'خلفية المعاينة'),
              style: theme.textTheme.labelLarge,
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final background in _PreviewBackground.values)
                  ChoiceChip(
                    label: Text(switch (background) {
                      _PreviewBackground.noor => _copy(context, 'Noor', 'نور'),
                      _PreviewBackground.light => _copy(
                        context,
                        'Light',
                        'فاتحة',
                      ),
                      _PreviewBackground.photo => _copy(
                        context,
                        'Photo',
                        'صورة',
                      ),
                    }),
                    selected: _background == background,
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _background = background);
                      _workspace.markNeedsBuild();
                    },
                  ),
              ],
            ),
            Wrap(
              spacing: 6,
              children: [
                FilterChip(
                  label: Text(_copy(context, 'Opaque', 'معتم')),
                  selected: _opaqueGlass,
                  onSelected: (value) => setState(() => _opaqueGlass = value),
                ),
                FilterChip(
                  label: Text(_copy(context, 'Custom colors', 'ألوان مخصصة')),
                  selected: _customGlass,
                  onSelected: (value) => setState(() => _customGlass = value),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => _show(reveal: true),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(_copy(context, 'Show notification', 'اعرض الإشعار')),
          ),
          const SizedBox(height: 8),
          Text(
            _copy(
              context,
              'Use the close button or swipe to dismiss.',
              'أغلق الإشعار من زر الإغلاق أو بالسحب.',
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mobile = MediaQuery.sizeOf(context).width < 600;
    return _Panel(
      key: _previewPanel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.space_dashboard_outlined,
                size: 20,
                color: colors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _copy(context, 'Live preview', 'المعاينة المباشرة'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: Snackly.hide,
                child: Text(_copy(context, 'Dismiss', 'أغلق الإشعار')),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: EdgeInsets.all(mobile ? 10 : 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(21),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF282044), Color(0xFF533E91)],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: SizedBox(
                height: mobile ? 350 : 342,
                child: Overlay(initialEntries: [_workspace]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkspace(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      key: _anchor,
      color: colors.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_style == _PreviewStyle.glass)
            _GlassPreviewBackdrop(background: _background),
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Material(
                  color: _style == _PreviewStyle.glass
                      ? colors.surface.withValues(alpha: .94)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: _style == _PreviewStyle.glass
                        ? const EdgeInsets.all(14)
                        : EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 17,
                              backgroundColor: colors.primaryContainer,
                              foregroundColor: colors.onPrimaryContainer,
                              child: const Icon(
                                Icons.folder_copy_outlined,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                _copy(context, 'Workspace', 'مساحة العمل'),
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _copy(context, 'Project settings', 'إعدادات المشروع'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          key: const ValueKey('project-name'),
                          decoration: InputDecoration(
                            labelText: _copy(
                              context,
                              'Project name',
                              'اسم المشروع',
                            ),
                            hintText: _copy(
                              context,
                              'Release notes',
                              'ملاحظات الإصدار',
                            ),
                            helperText: _copy(
                              context,
                              'Press Enter to preview a save.',
                              'اضغط إدخال لمعاينة الحفظ.',
                            ),
                            helperMaxLines: 2,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          textInputAction: TextInputAction.done,
                          onSubmitted: (value) => _show(
                            type: SnackbarType.success,
                            savedName: value.trim().isEmpty
                                ? null
                                : value.trim(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: OutlinedButton(
                            onPressed: () => _show(type: SnackbarType.success),
                            child: Text(
                              _copy(context, 'Save changes', 'احفظ التغييرات'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPreviewBackdrop extends StatelessWidget {
  const _GlassPreviewBackdrop({required this.background});

  final _PreviewBackground background;

  @override
  Widget build(BuildContext context) => switch (background) {
    _PreviewBackground.noor => const CustomPaint(
      painter: _NoorAmbientPainter(),
    ),
    _PreviewBackground.light => const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC5EDD8), Color(0xFFFAF4E4), Color(0xFFF2D8A5)],
        ),
      ),
    ),
    _PreviewBackground.photo => Image.asset(
      'assets/glass-backdrop.webp',
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    ),
  };
}

class _NoorAmbientPainter extends CustomPainter {
  const _NoorAmbientPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = const Color(0xFF080D0B));
    void glow(Offset center, double radius, Color color) {
      final shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawRect(bounds, Paint()..shader = shader);
    }

    glow(
      Offset(size.width * .88, size.height * .12),
      size.width * .85,
      const Color(0xA52B896B),
    );
    glow(
      Offset(size.width * .03, size.height * .67),
      size.width * .80,
      const Color(0x855F5030),
    );
  }

  @override
  bool shouldRepaint(_NoorAmbientPainter oldDelegate) => false;
}

class _Panel extends StatelessWidget {
  const _Panel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }
}
