import 'dart:async';
import 'dart:io';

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
import 'ui/autostart.dart';
import 'ui/quick_add.dart';
import 'ui/tray.dart';
import 'update/update_state.dart';
import 'ui/app_icons.dart';

late final AppDatabase db;
late final SyncService sync;

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('it_IT');
  db = AppDatabase();
  await seedIfEmpty(db);
  sync = SyncService(db, DriveAuth.create());
  await generateRecurrings(db);
  await db.touchStyledCategories();
  await refreshAllRecurringInstances(db);
  await assignMissingCategoryColors(db);
  // Con l'app aperta, ricontrolla ogni ora: allo scattare di un nuovo periodo o giorno
  // i ricorrenti vengono applicati da soli, senza riavviare.
  Timer.periodic(const Duration(hours: 1), (_) => generateRecurrings(db));
  runApp(const BudgetRunApp());
  unawaited(_startTray(args));
  if (Autostart.supported) unawaited(Autostart().repair());
  unawaited(QuickAdd.start());
  updates.loadVersion();
  // Controllo aggiornamenti a metà strada dall'avvio, senza rallentare l'apertura.
  unawaited(
    Future<void>.delayed(
      const Duration(seconds: 6),
      () => updates.checkAndDownload(auto: true),
    ),
  );
  await sync.start();
}

/// Icona nell'area di notifica (solo Linux). Con `--minimized` l'app parte nascosta lì.
Future<void> _startTray(List<String> args) async {
  if (!Platform.isLinux) return;
  final pal = paletteById(await db.watchSetting('themePalette').first);
  final style = iconStyleOf(await db.watchSetting('iconStyle').first);
  final ok = await Tray.instance.start(
    palette: pal,
    style: style,
    onQuit: () async {
      await db.close();
      exit(0);
    },
  );
  if (!ok) {
    // Niente area di notifica sul desktop: la finestra deve comparire comunque.
    if (args.contains('--minimized')) await Tray.instance.show();
    return;
  }
  db
      .watchSetting('closeToTray')
      .listen((v) => Tray.instance.setCloseToTray(v != 'false'));
}

String _activeIconStyle = '';

class BudgetRunApp extends StatelessWidget {
  const BudgetRunApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: db.watchSetting('uiIcons'),
      builder: (context, uSnap) {
        final idx = uiIconStyleIndex(uSnap.data);
        if (idx != activeUiIconStyle) {
          activeUiIconStyle = idx;
          // Le icone sono già scritte nei widget: serve rifare l'intera interfaccia (senza perdere la pagina aperta).
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => WidgetsBinding.instance.reassembleApplication(),
          );
        }
        return _themed();
      },
    );
  }

  Widget _themed() {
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
              if (Tray.instance.active) Tray.instance.setIcon(pal, style);
            }
            return _app(pal, themeModeOf(mSnap.data));
          },
        ),
      ),
    );
  }

  Widget _app(AppPalette pal, ThemeMode mode) {
    return MaterialApp(
      navigatorKey: navigatorKey,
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
