import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../core/money.dart';
import '../core/period.dart';
import '../data/database.dart';
import '../data/recurring.dart';
import '../data/recurring_detect.dart';
import '../data/seed.dart';
import '../main.dart';
import 'app_icons.dart';
import 'category_icons.dart';

/// Movimenti ricorrenti mensili (affitto, abbonamenti, stipendio…).
class RecurringPage extends StatelessWidget {
  const RecurringPage({super.key});

  Future<void> _edit(BuildContext context, Recurring? r) async {
    final accounts = await db.watchAccounts().first;
    final cats = await db.watchCategories().first;
    final startDay = await db.watchStartDay().first;
    if (!context.mounted || accounts.isEmpty) return;

    var kind = r?.kind ?? 'expense';
    var accountId = r?.accountId ?? accounts.first.id;
    String? toAccountId = r?.toAccountId;
    var saving = r?.saving ?? false;
    String? categoryId = r?.categoryId;
    var day = r?.dayOfMonth ?? 1;
    final amount = TextEditingController(
      text: r == null
          ? ''
          : (r.amountCents / 100).toStringAsFixed(2).replaceAll('.', ','),
    );
    final note = TextEditingController(text: r?.note ?? '');
    const border = OutlineInputBorder();
    const gap = SizedBox(height: 12);

    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setS) {
          final catList = cats.where((c) => c.kind == kind).toList();
          if (categoryId != null && !catList.any((c) => c.id == categoryId))
            categoryId = null;
          if (toAccountId == accountId) toAccountId = null;
          final isTransfer = kind == 'transfer';
          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 24,
            ),
            title: Text(r == null ? 'Nuovo ricorrente' : 'Modifica ricorrente'),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 'expense', label: Text('Uscita')),
                        ButtonSegment(value: 'income', label: Text('Entrata')),
                        ButtonSegment(
                          value: 'transfer',
                          label: Text('Giroconto'),
                        ),
                      ],
                      selected: {kind},
                      onSelectionChanged: (s) => setS(() => kind = s.first),
                    ),
                    gap,
                    TextField(
                      controller: amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Importo',
                        suffixText: '€',
                        border: border,
                      ),
                    ),
                    gap,
                    DropdownButtonFormField<String>(
                      initialValue: accountId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: isTransfer ? 'Da conto' : 'Conto',
                        border: border,
                      ),
                      items: [
                        for (final a in accounts)
                          DropdownMenuItem(value: a.id, child: Text(a.name)),
                      ],
                      onChanged: (v) => setS(() => accountId = v!),
                    ),
                    gap,
                    if (isTransfer)
                      DropdownButtonFormField<String>(
                        key: ValueKey('to-$accountId'),
                        initialValue: toAccountId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'A conto',
                          border: border,
                        ),
                        items: [
                          for (final a in accounts.where(
                            (a) => a.id != accountId,
                          ))
                            DropdownMenuItem(value: a.id, child: Text(a.name)),
                        ],
                        onChanged: (v) => setS(() => toAccountId = v),
                      )
                    else
                      DropdownButtonFormField<String?>(
                        initialValue: categoryId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Categoria',
                          border: border,
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Nessuna'),
                          ),
                          for (final c in catList)
                            DropdownMenuItem<String?>(
                              value: c.id,
                              child: categoryLabel(context, c),
                            ),
                        ],
                        onChanged: (v) => setS(() => categoryId = v),
                      ),
                    if (isTransfer)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Messo da parte'),
                        subtitle: const Text(
                          'Risparmio o investimento: nel report non conta come spesa',
                        ),
                        value: saving,
                        onChanged: (v) => setS(() => saving = v),
                      )
                    else
                      gap,
                    DropdownButtonFormField<int>(
                      initialValue: day,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Giorno del mese',
                        border: border,
                      ),
                      items: [
                        for (var i = 1; i <= 31; i++)
                          DropdownMenuItem(value: i, child: Text('$i')),
                      ],
                      onChanged: (v) => setS(() => day = v!),
                    ),
                    gap,
                    TextField(
                      controller: note,
                      decoration: const InputDecoration(
                        labelText: 'Nota',
                        border: border,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: const Text('Annulla'),
              ),
              FilledButton(
                onPressed: () {
                  if (isTransfer && toAccountId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Scegli un conto di destinazione'),
                      ),
                    );
                    return;
                  }
                  Navigator.pop(d, true);
                },
                child: const Text('Salva'),
              ),
            ],
          );
        },
      ),
    );
    final cents = parseCents(amount.text);
    if (ok != true || cents == null || cents <= 0) return;
    final recId = r?.id ?? newId();
    await db.upsertRecurring(
      RecurringsCompanion(
        id: Value(recId),
        kind: Value(kind),
        accountId: Value(accountId),
        toAccountId: Value(kind == 'transfer' ? toAccountId : null),
        categoryId: Value(kind == 'transfer' ? null : categoryId),
        amountCents: Value(cents),
        dayOfMonth: Value(day),
        saving: Value(kind == 'transfer' && saving),
        note: Value(note.text.trim()),
        // Un nuovo ricorrente parte dal periodo corrente; uno modificato mantiene il suo inizio.
        fromPeriod: Value(
          r?.fromPeriod ??
              Period.forDate(DateTime.now(), startDay: startDay).key,
        ),
        updatedAt: Value(AppDatabase.now()),
        deleted: const Value(false),
      ),
    );
    // I movimenti futuri già creati prendono subito categoria, importo, conto e data nuovi.
    await refreshRecurringInstances(db, recId);
    await generateRecurrings(db);
  }

  Future<void> _delete(BuildContext context, Recurring r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Eliminare il ricorrente?'),
        content: Text(
          r.note.isEmpty
              ? 'Verrà eliminato anche dai movimenti futuri previsti.'
              : '"${r.note}" verrà eliminato anche dai movimenti futuri previsti.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await db.deleteRecurring(r.id);
    await generateRecurrings(db);
  }

  /// Cerca tra i movimenti futuri quelli che si ripetono ogni mese e li trasforma in ricorrenti.
  Future<void> _convert(BuildContext context) async {
    final all = await db.watchTransactions().first;
    final names = {
      for (final a in await db.watchAccounts().first) a.id: a.name,
    };
    final cands = detectRecurringCandidates(all, DateTime.now());
    if (!context.mounted) return;
    if (cands.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nessun movimento futuro ripetuto trovato.'),
        ),
      );
      return;
    }
    final chosen = {for (final c in cands) c.key};
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setS) => AlertDialog(
          title: const Text('Converti in ricorrenti'),
          content: SizedBox(
            width: 420,
            child: ListView(
              shrinkWrap: true,
              children: [
                const Text(
                  'Questi movimenti futuri si ripetono ogni mese. Convertiti, diventano ricorrenti e i singoli movimenti futuri vengono sostituiti.',
                ),
                for (final c in cands)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: chosen.contains(c.key),
                    onChanged: (v) => setS(
                      () => v! ? chosen.add(c.key) : chosen.remove(c.key),
                    ),
                    title: Text(
                      c.first.note.trim().isEmpty
                          ? (names[c.first.accountId] ?? 'Movimento')
                          : c.first.note.trim(),
                    ),
                    subtitle: Text(
                      '${names[c.first.accountId] ?? '?'} · giorno ${c.day} · ${c.txs.length} volte',
                    ),
                    secondary: Text(
                      formatCents(c.first.amountCents),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Annulla'),
            ),
            FilledButton(
              onPressed: chosen.isEmpty ? null : () => Navigator.pop(d, true),
              child: Text('Converti (${chosen.length})'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await convertToRecurring(db, cands.where((c) => chosen.contains(c.key)));
    await generateRecurrings(db);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimenti ricorrenti'),
        actions: [
          IconButton(
            tooltip: 'Trova nei movimenti futuri',
            icon: Icon(ic(Icons.auto_fix_high)),
            onPressed: () => _convert(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, null),
        child: Icon(ic(Icons.add)),
      ),
      body: StreamBuilder<List<Recurring>>(
        stream: db.watchRecurrings(),
        builder: (context, snap) {
          final list = snap.data ?? const <Recurring>[];
          if (list.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Nessun movimento ricorrente. Aggiungine uno con il pulsante +.',
                ),
              ),
            );
          }
          return ListView(
            children: [
              for (final r in list)
                ListTile(
                  leading: Icon(
                    r.kind == 'transfer'
                        ? ic(Icons.swap_horiz)
                        : r.kind == 'income'
                        ? ic(Icons.south_west)
                        : ic(Icons.north_east),
                  ),
                  title: Text(
                    r.note.isEmpty
                        ? (r.kind == 'transfer' ? 'Giroconto' : 'Ricorrente')
                        : r.note,
                  ),
                  subtitle: Text('Ogni mese il giorno ${r.dayOfMonth}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatCents(r.amountCents),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        tooltip: 'Elimina',
                        icon: Icon(ic(Icons.delete_outline)),
                        onPressed: () => _delete(context, r),
                      ),
                    ],
                  ),
                  onTap: () => _edit(context, r),
                  onLongPress: () => _delete(context, r),
                ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Usa il cestino per eliminare. I movimenti già confermati restano, quelli futuri previsti vengono tolti.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
