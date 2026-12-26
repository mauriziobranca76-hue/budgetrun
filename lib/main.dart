import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/database.dart';
import 'data/recurring.dart';
import 'data/seed.dart';
import 'sync/drive_auth.dart';
import 'sync/sync_service.dart';
import 'ui/app_theme.dart';
import 'ui/home_page.dart';

late final AppDatabase db;
late final SyncService sync;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('it_IT');
  db = AppDatabase();
  await seedIfEmpty(db);
  sync = SyncService(db, DriveAuth.create());
  await generateRecurrings(db);
  // Con l'app aperta, ricontrolla ogni ora: allo scattare di un nuovo periodo o giorno
  // i ricorrenti vengono applicati da soli, senza riavviare.
  Timer.periodic(const Duration(hours: 1), (_) => generateRecurrings(db));
  runApp(const BudgetRunApp());
  await sync.start();
}

String _activeIconStyle = '';

class BudgetRunApp extends StatelessWidget {
  const BudgetRunApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: db.watchSetting('themePalette'),
      builder: (context, pSnap) => StreamBuilder<String?>(
        stream: db.watchSetting('themeMode'),
        builder: (context, mSnap) => StreamBuilder<String?>(
          stream: db.watchSetting('iconStyle'),
          builder: (context, iSnap) {
            final pal = paletteById(pSnap.data);
            final style = iconStyleOf(iSnap.data);
            if (pal != activePalette || style != _activeIconStyle) {
              activePalette = pal;
              _activeIconStyle = style;
              applyWindowIcon(pal, style);
            }
            return _app(pal, themeModeOf(mSnap.data));
          },
        ),
      ),
    );
  }

  Widget _app(AppPalette pal, ThemeMode mode) {
    return MaterialApp(
      title: 'BudgetRun',
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: buildTheme(pal, Brightness.light),
      darkTheme: buildTheme(pal, Brightness.dark),
      locale: const Locale('it', 'IT'),
      supportedLocales: const [Locale('it', 'IT')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomePage(),
    );
  }
}
