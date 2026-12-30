import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/quick/quick_add.dart';
import '../domain/look.dart';
import '../domain/quick_entry.dart';
import '../features/quick/quick_sheet.dart';
import '../l10n/app_localizations.dart';
import '../ui/dates.dart';
import '../ui/languages.dart';
import '../ui/palette_for.dart';
import '../ui/scripts.dart';
import '../ui/theme.dart';

/// The small sheet over the home screen. It has no providers and no database:
/// what it saves waits in the encrypted inbox until the app takes it.
class QuickAddApp extends StatefulWidget {
  const QuickAddApp({this.host = const PlatformQuickSheetHost(), super.key});

  final QuickSheetHost host;

  @override
  State<QuickAddApp> createState() => _QuickAddAppState();
}

class _QuickAddAppState extends State<QuickAddApp> {
  QuickSettings? _settings;
  String? _category;

  @override
  void initState() {
    super.initState();
    writePlainDigits();
    _open();
  }

  Future<void> _open() async {
    QuickSettings? settings;
    String? category;
    try {
      settings = await widget.host.settings();
      category = await widget.host.category();
    } on Object {
      settings = null;
    }
    if (!mounted) return;
    // A lock that is new since the tap. The next tap goes through the app.
    if (settings == null) return unawaited(widget.host.close());
    setState(() {
      _settings = settings;
      _category = category;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    if (settings == null) return const SizedBox.expand();
    final parts = settings.region.split('-');
    final locale = appLocale(
      chosen: settings.language,
      country: parts.length > 1 ? parts.last : null,
    );
    final script = Script.of(locale.languageCode);
    final look = settings.look;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      color: const Color(0x00000000),
      localizationsDelegates: Texts.localizationsDelegates,
      locale: locale,
      supportedLocales: dateRegions,
      theme: themeFor(paletteFor(look, PaletteBase.day), script: script),
      darkTheme: themeFor(
        paletteFor(
          look,
          look.trueBlack ? PaletteBase.black : PaletteBase.night,
        ),
        script: script,
      ),
      themeMode: switch (look.mode) {
        LookMode.system => ThemeMode.system,
        LookMode.light => ThemeMode.light,
        LookMode.dark => ThemeMode.dark,
      },
      home: QuickSheet(
        host: widget.host,
        settings: settings,
        category: _category,
      ),
    );
  }
}
