import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:snackly/snackly.dart';

void main() => runApp(const SnacklyExample());

class SnacklyExample extends StatefulWidget {
  const SnacklyExample({super.key});

  @override
  State<SnacklyExample> createState() => _SnacklyExampleState();
}

class _SnacklyExampleState extends State<SnacklyExample> {
  bool _arabic = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: Locale(_arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: Builder(
        builder: (context) {
          String label(String english, String arabic) =>
              _arabic ? arabic : english;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Snackly'),
              actions: [
                TextButton(
                  onPressed: () {
                    Snackly.hide();
                    setState(() => _arabic = !_arabic);
                  },
                  child: Text(label('العربية', 'English')),
                ),
              ],
            ),
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        labelText: label(
                          'Open the keyboard',
                          'افتح لوحة المفاتيح',
                        ),
                      ),
                      onSubmitted: (value) => Snackly.success(
                        context: context,
                        title: label('Saved', 'تم الحفظ'),
                        message: value,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Snackly.success(
                        context: context,
                        title: label('Saved', 'تم الحفظ'),
                        message: label(
                          'Your settings are ready.',
                          'تم حفظ إعداداتك.',
                        ),
                      ),
                      child: Text(label('Show success', 'اعرض رسالة نجاح')),
                    ),
                    OutlinedButton(
                      onPressed: () => Snackly.error(
                        context: context,
                        title: label('Upload failed', 'تعذّر الرفع'),
                        position: SnackbarPosition.top,
                        style: SnackbarStyle.outlined,
                        actionLabel: label('Retry upload', 'أعد محاولة الرفع'),
                        onActionPressed: () => Snackly.loading(
                          context: context,
                          title: label('Uploading', 'جارٍ الرفع'),
                          progressValue: 0.45,
                          showCloseButton: true,
                        ),
                      ),
                      child: Text(label('Show an error', 'اعرض رسالة خطأ')),
                    ),
                    OutlinedButton(
                      onPressed: () => Snackly.loading(
                        context: context,
                        title: label('Uploading', 'جارٍ الرفع'),
                        message: label(
                          'The upload is 45% complete.',
                          'اكتمل رفع 45٪.',
                        ),
                        progressValue: 0.45,
                        showCloseButton: true,
                      ),
                      child: Text(label('Show progress', 'اعرض تقدّم الرفع')),
                    ),
                    TextButton(
                      onPressed: Snackly.hide,
                      child: Text(label('Dismiss', 'أغلق الرسالة')),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
