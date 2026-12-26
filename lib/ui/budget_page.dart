import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../core/money.dart';
import '../core/period.dart';
import '../data/database.dart';
import '../main.dart';
import 'app_icons.dart';
import 'category_icons.dart';

/// Budget mensile per categoria e report delle spese del periodo.
class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key, required this.period, required this.startDay});

  final Period period;
  final int startDay;

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  late Period _period = widget.period;

  Future<void> _editBudget(Category c, Budget? b) async {
    final ctrl = TextEditingController(text: b == null ? '' : (b.amountCents / 100).toStringAsFixed(2).replaceAll('.', ','));
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Budget mensile: ${c.name}'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(suffixText: '€', hintText: 'Vuoto = nessun budget'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annulla')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Salva')),
        ],
      ),
    );
    if (ok != true) return;
    final cents = parseCents(ctrl.text);
    final id = 'budget:${c.id}'; // un solo budget per categoria, uguale su ogni dispositivo
    if (cents == null || cents <= 0) {
      if (b != null) {
        await db.upsertBudget(BudgetsCompanion(
            id: Value(id), categoryId: Value(c.id), amountCents: Value(b.amountCents),
            deleted: const Value(true), updatedAt: Value(AppDatabase.now())));
      }
      return;
    }
    await db.upsertBudget(BudgetsCompanion(
      id: Value(id),
      categoryId: Value(c.id),
      amountCents: Value(cents),
      deleted: const Value(false),
      updatedAt: Value(AppDatabase.now()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Budget e report')),
      body: StreamBuilder<List<Category>>(
        stream: db.watchCategories(),
        builder: (context, cs) => StreamBuilder<List<Budget>>(
          stream: db.watchBudgets(),
          builder: (context, bs) => StreamBuilder<List<Transaction>>(
            stream: db.watchTransactions(),
            builder: (context, ts) {
              final cats = cs.data ?? const <Category>[];
              final budgets = {for (final b in bs.data ?? const <Budget>[]) b.categoryId: b};
              final txs = (ts.data ?? const <Transaction>[]).where((t) => t.period == _period.key && !t.planned).toList();

              int sum(String kind, String? catId) =>
                  txs.where((t) => t.kind == kind && t.categoryId == catId).fold(0, (s, t) => s + t.amountCents);

              final expCats = cats.where((c) => c.kind == 'expense').toList();
              final incCats = cats.where((c) => c.kind == 'income').toList();
              final uncategorizedExp = sum('expense', null);
              final totalExp = txs.where((t) => t.kind == 'expense').fold(0, (s, t) => s + t.amountCents);
              final totalBudget = expCats.fold(0, (s, c) => s + (budgets[c.id]?.amountCents ?? 0));

              return ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  Row(
                    children: [
                      IconButton(icon: Icon(ic(Icons.chevron_left)), onPressed: () => setState(() => _period = _period.previous)),
                      Expanded(
                        child: Text('${monthNames[_period.month - 1]} ${_period.year}',
                            textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                      ),
                      IconButton(icon: Icon(ic(Icons.chevron_right)), onPressed: () => setState(() => _period = _period.next)),
                    ],
                  ),
                  ListTile(
                    title: const Text('Totale uscite'),
                    subtitle: totalBudget > 0 ? Text('Budget complessivo ${formatCents(totalBudget)}') : null,
                    trailing: Text(formatCents(totalExp),
                        style: TextStyle(fontWeight: FontWeight.bold, color: totalBudget > 0 && totalExp > totalBudget ? scheme.error : null)),
                  ),
                  const Divider(),
                  const Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 0), child: Text('Uscite per categoria')),
                  for (final c in expCats) _row(c, sum('expense', c.id), budgets[c.id], scheme),
                  if (uncategorizedExp > 0)
                    ListTile(title: const Text('Senza categoria'), trailing: Text(formatCents(uncategorizedExp))),
                  const Divider(),
                  const Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 0), child: Text('Entrate per categoria')),
                  for (final c in incCats)
                    if (sum('income', c.id) > 0)
                      ListTile(
                        leading: CircleAvatar(
                            backgroundColor: (categoryColor(c) ?? scheme.primary).withValues(alpha: .14),
                            child: categoryGlyph(c, color: categoryColor(c) ?? scheme.primary)),
                        title: Text(c.name),
                        trailing: Text(formatCents(sum('income', c.id)))),
                  if (sum('income', null) > 0)
                    ListTile(title: const Text('Senza categoria'), trailing: Text(formatCents(sum('income', null)))),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _row(Category c, int spent, Budget? b, ColorScheme scheme) {
    final budget = b?.amountCents ?? 0;
    final over = budget > 0 && spent > budget;
    final cc = categoryColor(c) ?? scheme.primary;
    return ListTile(
      leading: CircleAvatar(backgroundColor: cc.withValues(alpha: .14), child: categoryGlyph(c, color: cc)),
      title: Text(c.name),
      subtitle: budget > 0
          ? Padding(
              padding: const EdgeInsets.only(top: 6),
              child: LinearProgressIndicator(
                value: (spent / budget).clamp(0, 1).toDouble(),
                color: over ? scheme.error : null,
                minHeight: 6,
              ),
            )
          : const Text('Tocca per impostare un budget'),
      trailing: Text(
        budget > 0 ? '${formatCents(spent)} / ${formatCents(budget)}' : formatCents(spent),
        style: TextStyle(color: over ? scheme.error : null, fontWeight: FontWeight.w600),
      ),
      onTap: () => _editBudget(c, b),
    );
  }
}
