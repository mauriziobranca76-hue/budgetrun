import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../data/database.dart';
import '../data/seed.dart';
import '../main.dart';
import 'app_theme.dart';
import 'autostart.dart';
import 'category_icons.dart';
import 'import_page.dart';
import 'recurring_page.dart';
import 'sync_page.dart';
import 'app_icons.dart';
import '../update/update_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Impostazioni')),
      body: ListView(
        children: [
          StreamBuilder<int>(
            stream: db.watchStartDay(),
            initialData: AppDatabase.defaultStartDay,
            builder: (context, snap) {
              final day = snap.data!;
              return ListTile(
                leading: Icon(ic(Icons.event_repeat)),
                title: const Text('Giorno di inizio del mese'),
                subtitle: Text(
                  day == 1
                      ? 'Mese di calendario (dal 1 alla fine del mese)'
                      : 'Il mese di competenza inizia il giorno $day: le spese dal $day in poi vanno al mese successivo.',
                ),
                trailing: DropdownButton<int>(
                  value: day,
                  items: [
                    for (var d = 1; d <= 28; d++)
                      DropdownMenuItem(value: d, child: Text('$d')),
                  ],
                  onChanged: (v) {
                    if (v != null) db.setStartDay(v);
                  },
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Cambiando il giorno non vengono modificati i movimenti già salvati: '
              'ognuno conserva il proprio mese di competenza.',
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              'Aspetto',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ),
          StreamBuilder<String?>(
            stream: db.watchSetting('themePalette'),
            builder: (context, snap) {
              final current = paletteById(snap.data);
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Wrap(
                  spacing: 14,
                  runSpacing: 10,
                  children: [
                    for (final p in palettes)
                      Tooltip(
                        message: p.name,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => db.setSetting('themePalette', p.id),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [p.gradientDark, p.gradientLight],
                              ),
                              border: Border.all(
                                color: p.id == current.id
                                    ? Theme.of(context).colorScheme.onSurface
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: p.id == current.id
                                ? Icon(ic(Icons.check), color: Colors.white)
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Il colore cambia l\'aspetto dell\'app e l\'icona.'),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text("Stile delle icone dell'interfaccia"),
          ),
          StreamBuilder<String?>(
            stream: db.watchSetting('uiIcons'),
            builder: (context, uSnap) {
              final cur = uiIconStyleIndex(uSnap.data);
              final scheme = Theme.of(context).colorScheme;
              const sample = [
                Icons.home,
                Icons.shopping_cart,
                Icons.settings,
                Icons.favorite,
                Icons.search,
              ];
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < uiIconStyles.length; i++)
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () =>
                            db.setSetting('uiIcons', uiIconStyles[i].$1),
                        child: Container(
                          width: 150,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: i == cur
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              width: i == cur ? 2.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                alignment: WrapAlignment.center,
                                children: [
                                  for (final b in sample)
                                    Icon(
                                      icAs(b, i),
                                      size: 22,
                                      color: i == cur ? scheme.primary : null,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                uiIconStyles[i].$2,
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text("Icona dell'app"),
          ),
          StreamBuilder<String?>(
            stream: db.watchSetting('themePalette'),
            builder: (context, pSnap) => StreamBuilder<String?>(
              stream: db.watchSetting('iconStyle'),
              builder: (context, iSnap) {
                final pal = paletteById(pSnap.data);
                final current = iconStyleOf(iSnap.data);
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      for (final (id, name) in iconStyles)
                        Tooltip(
                          message: name,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => db.setSetting('iconStyle', id),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: id == current
                                      ? Theme.of(context).colorScheme.onSurface
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(
                                  iconAsset(id, pal),
                                  width: 56,
                                  height: 56,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              "Su PC cambia l'icona della finestra e della barra; sul telefono l'icona dell'app resta quella installata.",
            ),
          ),
          StreamBuilder<String?>(
            stream: db.watchSetting('themeMode'),
            builder: (context, snap) => Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'system',
                    icon: Icon(ic(Icons.brightness_auto)),
                    label: Text('Automatico'),
                  ),
                  ButtonSegment(
                    value: 'light',
                    icon: Icon(ic(Icons.light_mode_outlined)),
                    label: Text('Chiaro'),
                  ),
                  ButtonSegment(
                    value: 'dark',
                    icon: Icon(ic(Icons.dark_mode_outlined)),
                    label: Text('Scuro'),
                  ),
                ],
                selected: {snap.data ?? 'system'},
                onSelectionChanged: (v) => db.setSetting('themeMode', v.first),
              ),
            ),
          ),
          const Divider(),
          if (Autostart.supported) const _AutostartTile(),
          if (Autostart.supported)
            StreamBuilder<String?>(
              stream: db.watchSetting('closeToTray'),
              builder: (context, snap) => SwitchListTile(
                secondary: Icon(ic(Icons.minimize)),
                title: const Text("Chiudi nell'area di notifica"),
                subtitle: const Text(
                  'La X della finestra la nasconde: BudgetRun resta attivo vicino all\'orologio. Per uscire: tasto destro sull\'icona → Esci',
                ),
                value: snap.data != 'false',
                onChanged: (v) =>
                    db.setSetting('closeToTray', v ? 'true' : 'false'),
              ),
            ),
          if (Autostart.supported) const Divider(),
          StreamBuilder<List<Account>>(
            stream: db.watchAccounts(),
            builder: (context, accSnap) => StreamBuilder<String?>(
              stream: db.watchDefaultAccount(),
              builder: (context, defSnap) {
                final accounts = accSnap.data ?? const <Account>[];
                final def = accounts.any((a) => a.id == defSnap.data)
                    ? defSnap.data
                    : null;
                return ListTile(
                  leading: Icon(ic(Icons.account_balance)),
                  title: const Text('Conto predefinito'),
                  subtitle: const Text(
                    'Si apre già selezionato nella pagina iniziale e nei nuovi movimenti',
                  ),
                  trailing: DropdownButton<String?>(
                    value: def,
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Tutti i conti'),
                      ),
                      for (final a in accounts)
                        DropdownMenuItem<String?>(
                          value: a.id,
                          child: Text(a.name),
                        ),
                    ],
                    onChanged: (v) => db.setDefaultAccount(v),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: Icon(ic(Icons.cloud_sync_outlined)),
            title: const Text('Sincronizzazione Google Drive'),
            trailing: Icon(ic(Icons.chevron_right)),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SyncPage()),
            ),
          ),
          ListTile(
            leading: Icon(ic(Icons.repeat)),
            title: const Text('Movimenti ricorrenti'),
            trailing: Icon(ic(Icons.chevron_right)),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RecurringPage()),
            ),
          ),
          ListTile(
            leading: Icon(ic(Icons.upload_file)),
            title: const Text('Importa da CSV'),
            trailing: Icon(ic(Icons.chevron_right)),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ImportPage()),
            ),
          ),
          const Divider(),
          const _UpdateTile(),
          ListTile(
            leading: Icon(ic(Icons.category_outlined)),
            title: const Text('Categorie'),
            trailing: Icon(ic(Icons.chevron_right)),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CategoriesPage()),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interruttore "Avvia con il computer" (solo PC).
class _AutostartTile extends StatefulWidget {
  const _AutostartTile();

  @override
  State<_AutostartTile> createState() => _AutostartTileState();
}

class _AutostartTileState extends State<_AutostartTile> {
  final _auto = Autostart();
  late bool _on = _auto.enabled;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: Icon(ic(Icons.power_settings_new)),
    title: const Text('Avvia con il computer'),
    subtitle: const Text(
      "Parte da solo quando accedi, ridotto a icona vicino all'orologio, e sincronizza i dati",
    ),
    value: _on,
    onChanged: (v) async {
      await _auto.set(v);
      if (mounted) setState(() => _on = _auto.enabled);
    },
  );
}

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  /// Nuova categoria, oppure modifica di [existing] (nome e tipo).
  Future<void> _edit(BuildContext context, [Category? existing]) async {
    final name = TextEditingController(text: existing?.name ?? '');
    var kind = existing?.kind ?? 'expense';
    String? iconKey = existing?.icon; // null = automatica dal nome
    // Una categoria nuova parte da un colore non ancora usato dalle altre.
    int? colorValue =
        existing?.color ??
        (existing == null
            ? freeCategoryColor(
                (await db.watchCategories().first).map((c) => c.color),
              )
            : null);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(
            existing == null ? 'Nuova categoria' : 'Modifica categoria',
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: name,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Nome',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'expense', label: Text('Uscita')),
                      ButtonSegment(value: 'income', label: Text('Entrata')),
                    ],
                    selected: {kind},
                    onSelectionChanged: (s) => setS(() => kind = s.first),
                  ),
                  const SizedBox(height: 16),
                  const Text('Colore'),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setS(() => colorValue = null),
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: Theme.of(c)
                              .colorScheme
                              .surfaceContainerHighest,
                          child: colorValue == null
                              ? Icon(ic(Icons.check), size: 16)
                              : Icon(ic(Icons.block), size: 14),
                        ),
                      ),
                      for (final v in categoryColorChoices)
                        InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => setS(() => colorValue = v),
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Color(v),
                            child: colorValue == v
                                ? Icon(
                                    ic(Icons.check),
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Emoji colorate'),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final e in categoryEmojiChoices)
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setS(() => iconKey = 'e:$e'),
                          child: Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: iconKey == 'e:$e'
                                  ? Theme.of(c).colorScheme.primaryContainer
                                  : null,
                              border: Border.all(
                                color: iconKey == 'e:$e'
                                    ? Theme.of(c).colorScheme.primary
                                    : Theme.of(c).colorScheme.outlineVariant,
                              ),
                            ),
                            child: Text(
                              e,
                              style: const TextStyle(
                                fontSize: 22,
                                height: 1,
                                fontFamilyFallback: [
                                  'Noto Color Emoji',
                                  'Apple Color Emoji',
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Un\'altra emoji',
                      hintText: 'Scrivi o incolla un\'emoji',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (v) {
                      final t = v.trim();
                      if (t.isNotEmpty) setS(() => iconKey = 'e:$t');
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Icone'),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Tooltip(
                        message: 'Automatica dal nome',
                        child: ChoiceChip(
                          label: const Text('Auto'),
                          selected: iconKey == null,
                          onSelected: (_) => setS(() => iconKey = null),
                        ),
                      ),
                      for (final e in categoryIconChoices.entries)
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setS(() => iconKey = e.key),
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: iconKey == e.key
                                  ? (colorValue != null
                                        ? Color(colorValue!)
                                        : Theme.of(c).colorScheme.primary)
                                  : null,
                              border: Border.all(
                                color: Theme.of(c).colorScheme.outlineVariant,
                              ),
                            ),
                            child: Icon(
                              ic(e.value),
                              size: 22,
                              color: iconKey == e.key
                                  ? Colors.white
                                  : (colorValue != null
                                        ? Color(colorValue!)
                                        : null),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Annulla'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Salva'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    await db.upsertCategory(
      CategoriesCompanion.insert(
        id: existing?.id ?? newId(),
        name: name.text.trim(),
        kind: kind,
        icon: Value(iconKey),
        color: Value(colorValue),
        updatedAt: AppDatabase.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorie')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context),
        child: Icon(ic(Icons.add)),
      ),
      body: StreamBuilder<List<Category>>(
        stream: db.watchCategories(),
        builder: (context, snap) {
          final cats = snap.data ?? const <Category>[];
          Widget tile(Category c) => ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  (categoryColor(c) ?? Theme.of(context).colorScheme.primary)
                      .withValues(alpha: .14),
              child: categoryGlyph(
                c,
                color:
                    categoryColor(c) ?? Theme.of(context).colorScheme.primary,
              ),
            ),
            title: Text(c.name),
            onTap: () => _edit(context, c),
            trailing: IconButton(
              icon: Icon(ic(Icons.delete_outline)),
              onPressed: () => db.deleteCategory(c.id),
            ),
          );
          Widget header(String text, int n) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              '$text ($n)',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          );
          final expenses = cats.where((c) => c.kind != 'income').toList();
          final incomes = cats.where((c) => c.kind == 'income').toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              header('Uscite', expenses.length),
              for (final c in expenses) tile(c),
              header('Entrate', incomes.length),
              for (final c in incomes) tile(c),
            ],
          );
        },
      ),
    );
  }
}

/// Versione installata, controllo manuale e interruttore del controllo all'avvio.
class _UpdateTile extends StatelessWidget {
  const _UpdateTile();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: updates,
      builder: (context, _) {
        final u = updates;
        final subtitle = switch (u.status) {
          UpdateStatus.checking => 'Controllo in corso…',
          UpdateStatus.downloading =>
            'Scarico la versione ${u.info?.version}… ${(u.progress * 100).round()}%',
          UpdateStatus.ready =>
            'Versione ${u.info?.version} scaricata, pronta da installare',
          UpdateStatus.upToDate => 'Sei aggiornato',
          UpdateStatus.error => u.error ?? 'Errore',
          UpdateStatus.idle => 'Tocca per cercare aggiornamenti',
        };
        return Column(
          children: [
            ListTile(
              leading: Icon(ic(Icons.info)),
              title: Text(
                'BudgetRun ${u.version.isEmpty ? '' : 'versione ${u.version}'}',
              ),
              subtitle: Text(subtitle),
              trailing: u.status == UpdateStatus.ready
                  ? FilledButton(
                      onPressed: () => u.install(context),
                      child: const Text('Installa'),
                    )
                  : (u.status == UpdateStatus.checking ||
                            u.status == UpdateStatus.downloading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : IconButton(
                            tooltip: 'Cerca aggiornamenti',
                            icon: Icon(ic(Icons.refresh)),
                            onPressed: () => u.checkAndDownload(),
                          )),
            ),
            StreamBuilder<String?>(
              stream: db.watchSetting('autoUpdate'),
              builder: (context, snap) => SwitchListTile(
                secondary: Icon(ic(Icons.system_update)),
                title: const Text("Controlla gli aggiornamenti all'avvio"),
                subtitle: const Text(
                  'Se ce n\'è uno nuovo lo scarica da solo; l\'installazione la confermi tu',
                ),
                value: snap.data != 'false',
                onChanged: (v) =>
                    db.setSetting('autoUpdate', v ? 'true' : 'false'),
              ),
            ),
          ],
        );
      },
    );
  }
}
