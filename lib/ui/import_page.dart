import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/money.dart';
import '../core/period.dart';
import '../data/csv_import.dart';
import '../data/database.dart';
import '../main.dart';
import 'app_icons.dart';
import 'category_icons.dart';

/// Importazione di movimenti da un file CSV (es. esportazione da Home Money o dalla banca).
class ImportPage extends StatefulWidget {
  const ImportPage({super.key});

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  CsvParseResult? _result;
  String? _fileName;
  String? _error;
  String? _accountId;
  bool _createMissing = true;
  bool _busy = false;
  String? _imported;
  bool _includeFuture = true;

  Future<void> _pick() async {
    setState(() {
      _error = null;
      _imported = null;
    });
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
    );
    if (picked.isEmpty) return;
    final f = picked.first;
    try {
      final bytes = await f.readAsBytes();
      String text;
      try {
        text = utf8.decode(bytes);
      } on FormatException {
        text = latin1.decode(
          bytes,
        ); // molte esportazioni italiane non sono UTF-8
      }
      setState(() {
        _fileName = f.name;
        _result = parseCsv(text);
      });
    } catch (e) {
      setState(() => _error = 'Lettura del file non riuscita: $e');
    }
  }

  Future<void> _import() async {
    final result = _result!;
    setState(() => _busy = true);
    try {
      final startDay = await db.watchStartDay().first;
      final accounts = await db.watchAccounts().first;
      final cats = await db.watchCategories().first;
      final accByName = {for (final a in accounts) a.name.toLowerCase(): a.id};
      final catByKey = {
        for (final c in cats) '${c.kind}|${c.name.toLowerCase()}': c.id,
      };
      final now = AppDatabase.now();
      final today = DateTime.now();
      final endOfToday = DateTime(
        today.year,
        today.month,
        today.day,
        23,
        59,
        59,
      );
      final seen = <String, int>{};
      final createdAccounts =
          <String, int>{}; // id conto creato ora -> saldo iniziale (correzioni)
      var count = 0, transfers = 0, adjusts = 0, skippedFuture = 0;

      // Trova il conto per nome; se non esiste lo crea (id stabile: reimportare non lo duplica).
      Future<String> accountFor(String name) async {
        final key = name.toLowerCase();
        final existing = accByName[key];
        if (existing != null) return existing;
        final id = 'imp-acc:$key';
        accByName[key] = id;
        createdAccounts[id] = 0;
        await db.upsertAccount(
          AccountsCompanion.insert(
            id: id,
            name: name,
            sortOrder: const Value(50),
            updatedAt: now,
          ),
        );
        return id;
      }

      final usedColors = <int?>[
        for (final c in await db.watchCategories().first) c.color,
      ];
      Future<String?> categoryFor(String? name, String kind) async {
        if (name == null) return null;
        final key = '$kind|${name.toLowerCase()}';
        var id = catByKey[key];
        if (id == null && _createMissing) {
          id = 'imp-cat:$key';
          catByKey[key] = id;
          final color = freeCategoryColor(usedColors);
          usedColors.add(color);
          await db.upsertCategory(
            CategoriesCompanion.insert(
              id: id,
              name: name,
              kind: kind,
              color: Value(color),
              updatedAt: now,
            ),
          );
        }
        return id;
      }

      for (final r in result.rows) {
        if (!_includeFuture &&
            r.date.isAfter(
              DateTime(today.year, today.month, today.day, 23, 59, 59),
            )) {
          skippedFuture++;
          continue;
        }
        final accId = r.account != null
            ? await accountFor(r.account!)
            : _accountId;
        if (accId == null) continue;

        // Giroconto: la metà in uscita crea il movimento, quella in entrata si ignora.
        if (r.transferTo != null) {
          if (r.cents > 0) continue;
          final toId = await accountFor(r.transferTo!);
          final base = r.stableId(0);
          final n = seen.update(base, (v) => v + 1, ifAbsent: () => 0);
          await db.upsertTransaction(
            TransactionsCompanion(
              id: Value(r.stableId(n)),
              kind: const Value('transfer'),
              accountId: Value(accId),
              toAccountId: Value(toId),
              amountCents: Value(r.cents.abs()),
              date: Value(r.date),
              period: Value(Period.forDate(r.date, startDay: startDay).key),
              note: Value(r.note),
              planned: Value(r.date.isAfter(endOfToday)),
              updatedAt: Value(now),
              deleted: const Value(false),
            ),
          );
          transfers++;
          count++;
          continue;
        }

        // Correzione di saldo (es. "Introdotto il resto"): per i conti creati ora entra nel
        // saldo iniziale, così non falsa entrate e uscite dei mesi.
        if (r.isBalanceAdjust && createdAccounts.containsKey(accId)) {
          createdAccounts[accId] = createdAccounts[accId]! + r.cents;
          adjusts++;
          continue;
        }

        final kind = r.cents < 0 ? 'expense' : 'income';
        final catId = await categoryFor(r.category, kind);
        final base = r.stableId(0);
        final n = seen.update(base, (v) => v + 1, ifAbsent: () => 0);
        await db.upsertTransaction(
          TransactionsCompanion(
            id: Value(r.stableId(n)),
            kind: Value(kind),
            accountId: Value(accId),
            categoryId: Value(catId),
            amountCents: Value(r.cents.abs()),
            date: Value(r.date),
            period: Value(Period.forDate(r.date, startDay: startDay).key),
            note: Value(r.note),
            planned: Value(r.date.isAfter(endOfToday)),
            updatedAt: Value(now),
            deleted: const Value(false),
          ),
        );
        count++;
      }

      for (final e in createdAccounts.entries) {
        if (e.value == 0) continue;
        await (db.update(db.accounts)..where((a) => a.id.equals(e.key))).write(
          AccountsCompanion(
            initialCents: Value(e.value),
            updatedAt: Value(AppDatabase.now()),
          ),
        );
      }
      setState(
        () => _imported =
            '$count movimenti ($transfers giroconti)${adjusts > 0 ? ', $adjusts correzioni di saldo nel saldo iniziale' : ''}'
            '${skippedFuture > 0 ? ', $skippedFuture futuri saltati' : ''}.',
      );
    } catch (e) {
      setState(() => _error = 'Importazione non riuscita: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final needsAccount = r != null && !r.columns.containsKey('Conto');
    return Scaffold(
      appBar: AppBar(title: const Text('Importa da CSV')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Scegli un file CSV con almeno una colonna Data e una Importo (oppure Entrate e Uscite). '
            'Riconosco anche Descrizione, Categoria e Conto. Importare due volte lo stesso file non crea duplicati.',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _pick,
            icon: Icon(ic(Icons.upload_file)),
            label: const Text('Scegli file'),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (r != null) ...[
            const SizedBox(height: 16),
            Text(
              _fileName ?? '',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (r.columns.isEmpty || r.rows.isEmpty)
              const Text(
                'Non ho riconosciuto le colonne necessarie (Data e Importo). Controlla l\'intestazione del file.',
              )
            else ...[
              Text('Righe valide: ${r.rows.length} · scartate: ${r.skipped}'),
              const SizedBox(height: 4),
              Text(
                'Colonne riconosciute: ${r.columns.entries.map((e) => '${e.key} ← "${e.value}"').join(', ')}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (final row in r.rows.take(5))
                ListTile(
                  dense: true,
                  title: Text(
                    row.note.isEmpty ? '(senza descrizione)' : row.note,
                  ),
                  subtitle: Text(
                    '${row.date.day}/${row.date.month}/${row.date.year}${row.category != null ? ' · ${row.category}' : ''}',
                  ),
                  trailing: Text(formatCents(row.cents)),
                ),
              if (r.rows.length > 5) Text('… e altre ${r.rows.length - 5}'),
              const SizedBox(height: 12),
              if (needsAccount)
                StreamBuilder<List<Account>>(
                  stream: db.watchAccounts(),
                  builder: (context, snap) {
                    final accs = snap.data ?? const <Account>[];
                    _accountId ??= accs.isEmpty ? null : accs.first.id;
                    return DropdownButtonFormField<String>(
                      initialValue: _accountId,
                      decoration: const InputDecoration(
                        labelText: 'Importa nel conto',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final a in accs)
                          DropdownMenuItem(value: a.id, child: Text(a.name)),
                      ],
                      onChanged: (v) => setState(() => _accountId = v),
                    );
                  },
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Importa anche i movimenti futuri'),
                subtitle: const Text(
                  'Programmati dopo oggi: non cambiano il saldo attuale',
                ),
                value: _includeFuture,
                onChanged: (v) => setState(() => _includeFuture = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Crea le categorie mancanti'),
                value: _createMissing,
                onChanged: (v) => setState(() => _createMissing = v),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _import,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(ic(Icons.download_done)),
                label: Text('Importa ${r.rows.length} movimenti'),
              ),
            ],
          ],
          if (_imported != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text('Importati $_imported'),
            ),
        ],
      ),
    );
  }
}
