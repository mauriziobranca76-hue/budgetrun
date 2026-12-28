import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../core/money.dart';
import '../core/summary.dart';
import '../data/database.dart';
import '../data/seed.dart';
import '../main.dart';
import 'app_icons.dart';

/// Saldo iniziale da salvare perché il saldo attuale diventi [entered].
/// Conto nuovo: il valore inserito è il saldo iniziale. Conto esistente: si sposta
/// il saldo iniziale della differenza, senza toccare i movimenti.
int initialFor({required int entered, int? currentBalance, int? oldInitial}) {
  if (currentBalance == null || oldInitial == null) return entered;
  return oldInitial + (entered - currentBalance);
}

class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  /// [currentBalance]: saldo attuale del conto (iniziale + movimenti), null per un conto nuovo.
  static Future<void> edit(
    BuildContext context,
    Account? a,
    int? currentBalance,
  ) async {
    final name = TextEditingController(text: a?.name ?? '');
    final initial = TextEditingController(
      text: a == null
          ? '0'
          : (currentBalance! / 100).toStringAsFixed(2).replaceAll('.', ','),
    );
    var inReport = a?.inReport ?? true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(a == null ? 'Nuovo conto' : 'Modifica conto'),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  TextField(
                    controller: name,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Nome',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: initial,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: a == null ? 'Saldo iniziale' : 'Saldo attuale',
                      suffixText: '€',
                      helperText: a == null ? null : 'Scrivi il saldo giusto: l\'app corregge il saldo iniziale, i movimenti restano invariati.',
                      helperMaxLines: 3,
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Includi nel report'),
                    subtitle: const Text(
                      'Spegnilo per un conto di soli risparmi: le sue entrate e uscite non compaiono nel report.',
                    ),
                    value: inReport,
                    onChanged: (v) => setS(() => inReport = v),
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
    await db.upsertAccount(
      AccountsCompanion(
        id: Value(a?.id ?? newId()),
        name: Value(name.text.trim()),
        initialCents: Value(
          initialFor(
            entered: parseCents(initial.text) ?? 0,
            currentBalance: currentBalance,
            oldInitial: a?.initialCents,
          ),
        ),
        sortOrder: Value(a?.sortOrder ?? 99),
        inReport: Value(inReport),
        updatedAt: Value(AppDatabase.now()),
        deleted: const Value(false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conti')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => edit(context, null, null),
        child: Icon(ic(Icons.add)),
      ),
      body: StreamBuilder<List<Account>>(
        stream: db.watchAccounts(),
        builder: (context, accSnap) => StreamBuilder<List<Transaction>>(
          stream: db.watchTransactions(),
          builder: (context, txSnap) {
            final accounts = accSnap.data ?? const <Account>[];
            final lite = (txSnap.data ?? const <Transaction>[])
                .map(
                  (t) => TxLite(
                    kind: TxKind.values.firstWhere((k) => k.name == t.kind),
                    accountId: t.accountId,
                    toAccountId: t.toAccountId,
                    amountCents: t.amountCents,
                    date: t.date,
                    planned: t.planned,
                  ),
                )
                .toList();
            return ListView(
              children: [
                for (final a in accounts)
                  ListTile(
                    leading: Icon(ic(Icons.account_balance_wallet_outlined)),
                    title: Text(a.name),
                    trailing: Text(
                      formatCents(
                        accountBalance(
                          a.id,
                          a.initialCents,
                          lite,
                          asOf: DateTime.now(),
                        ),
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: () => edit(
                      context,
                      a,
                      accountBalance(
                        a.id,
                        a.initialCents,
                        lite,
                        asOf: DateTime.now(),
                      ),
                    ),
                    onLongPress: () async {
                      final del = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: Text('Eliminare "${a.name}"?'),
                          content: const Text(
                            'I suoi movimenti restano ma non saranno più visibili per conto.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(c, false),
                              child: const Text('Annulla'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(c, true),
                              child: const Text('Elimina'),
                            ),
                          ],
                        ),
                      );
                      if (del == true) await db.deleteAccount(a.id);
                    },
                  ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Tocca un conto per rinominarlo o correggerne il saldo, tieni premuto per eliminarlo.',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
