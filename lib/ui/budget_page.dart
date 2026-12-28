import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';

import '../core/money.dart';
import '../core/period.dart';
import '../data/database.dart';
import '../main.dart';
import 'app_icons.dart';
import 'category_icons.dart';
import 'pie_chart.dart';

/// Budget mensile per categoria e report delle spese del periodo.
class BudgetPage extends StatefulWidget {
  const BudgetPage({
    super.key,
    required this.period,
    required this.startDay,
    this.accountId,
  });

  final Period period;

  /// Conto da mostrare all'apertura (quello scelto nella Home); null = tutti, sommati.
  final String? accountId;
  final int startDay;

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  late Period _period = widget.period;
  late String? _accountId = widget.accountId;

  Future<void> _editBudget(Category c, Budget? b) async {
    final ctrl = TextEditingController(
      text: b == null
          ? ''
          : (b.amountCents / 100).toStringAsFixed(2).replaceAll('.', ','),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Budget mensile: ${c.name}'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Budget',
            border: OutlineInputBorder(),
            suffixText: '€',
            helperText: 'Vuoto = nessun budget',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Salva'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final cents = parseCents(ctrl.text);
    final id = 'budget:${c.id}'; // un solo budget per categoria, uguale su ogni dispositivo
    if (cents == null || cents <= 0) {
      if (b != null) {
        await db.upsertBudget(
          BudgetsCompanion(
            id: Value(id),
            categoryId: Value(c.id),
            amountCents: Value(b.amountCents),
            deleted: const Value(true),
            updatedAt: Value(AppDatabase.now()),
          ),
        );
      }
      return;
    }
    await db.upsertBudget(
      BudgetsCompanion(
        id: Value(id),
        categoryId: Value(c.id),
        amountCents: Value(cents),
        deleted: const Value(false),
        updatedAt: Value(AppDatabase.now()),
      ),
    );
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
          builder: (context, bs) => StreamBuilder<List<Account>>(
            stream: db.watchAccounts(),
            builder: (context, accs) => StreamBuilder<List<Transaction>>(
              stream: db.watchTransactions(),
              builder: (context, ts) {
                // Nel report entrano solo i conti con "Includi nel report" acceso.
                final accounts = (accs.data ?? const <Account>[])
                    .where((a) => a.inReport)
                    .toList();
                final includedIds = {for (final a in accounts) a.id};
                if (_accountId != null &&
                    !includedIds.contains(_accountId) &&
                    accounts.isNotEmpty)
                  _accountId = null;
                bool inScope(Transaction t) =>
                    includedIds.contains(t.accountId) &&
                    (_accountId == null || t.accountId == _accountId);
                final cats = cs.data ?? const <Category>[];
                final budgets = {
                  for (final b in bs.data ?? const <Budget>[]) b.categoryId: b,
                };
                final txs = (ts.data ?? const <Transaction>[])
                    .where(
                      (t) =>
                          t.period == _period.key && !t.planned && inScope(t),
                    )
                    .toList();

                int sum(String kind, String? catId) => txs
                    .where((t) => t.kind == kind && t.categoryId == catId)
                    .fold(0, (s, t) => s + t.amountCents);

                final expCats = cats.where((c) => c.kind == 'expense').toList();
                final incCats = cats.where((c) => c.kind == 'income').toList();
                final uncategorizedExp = sum('expense', null);
                final totalInc = txs
                    .where((t) => t.kind == 'income')
                    .fold(0, (s, t) => s + t.amountCents);
                // Messo da parte: giroconti segnati come risparmio/investimento.
                final setAside = txs
                    .where((t) => t.kind == 'transfer' && t.saving)
                    .fold(0, (s, t) => s + t.amountCents);
                // Previste: spese programmate nel periodo, non ancora confermate.
                final plannedExp = (ts.data ?? const <Transaction>[])
                    .where(
                      (t) =>
                          t.period == _period.key &&
                          t.planned &&
                          t.kind == 'expense' &&
                          inScope(t),
                    )
                    .fold(0, (s, t) => s + t.amountCents);
                final totalExp = txs
                    .where((t) => t.kind == 'expense')
                    .fold(0, (s, t) => s + t.amountCents);
                // Entrate previste: si sommano alle entrate già confermate.
                final plannedInc = (ts.data ?? const <Transaction>[])
                    .where(
                      (t) =>
                          t.period == _period.key &&
                          t.planned &&
                          t.kind == 'income' &&
                          inScope(t),
                    )
                    .fold(0, (s, t) => s + t.amountCents);
                final int income = totalInc + plannedInc;
                int plannedIncOf(String? catId) =>
                    (ts.data ?? const <Transaction>[])
                        .where(
                          (t) =>
                              t.period == _period.key &&
                              t.planned &&
                              t.kind == 'income' &&
                              t.categoryId == catId &&
                              inScope(t),
                        )
                        .fold(0, (s, t) => s + t.amountCents);
                // Entrate di una categoria: confermate + previste.
                int incomeOf(String? catId) =>
                    sum('income', catId) + plannedIncOf(catId);
                Widget? plannedNote(String? catId) {
                  final p = plannedIncOf(catId);
                  return p > 0
                      ? Text('di cui previste ${formatCents(p)}')
                      : null;
                }

                final int diff = income - totalExp - plannedExp - setAside;
                final totalBudget = expCats.fold(
                  0,
                  (s, c) => s + (budgets[c.id]?.amountCents ?? 0),
                );

                // Chi non ha un colore scelto ne riceve uno diverso dagli altri,
                // così le fette del grafico si distinguono.
                final used = <int?>[for (final c in cats) c.color];
                final colorOf = <String, Color>{};
                for (final c in expCats) {
                  final v = c.color ?? freeCategoryColor(used);
                  if (c.color == null) used.add(v);
                  colorOf[c.id] = Color(v);
                }

                final slices = [
                  for (final c in expCats)
                    if (sum('expense', c.id) > 0)
                      PieSlice(c.name, sum('expense', c.id), colorOf[c.id]!),
                  if (uncategorizedExp > 0)
                    PieSlice(
                      'Senza categoria',
                      uncategorizedExp,
                      scheme.outline,
                    ),
                ]..sort((a, b) => b.cents.compareTo(a.cents));
                // Le categorie minori finiscono in "Altre" per non affollare il grafico.
                final shown = slices.length > 7
                    ? [
                        ...slices.take(6),
                        PieSlice(
                          'Altre',
                          slices.skip(6).fold(0, (x, e) => x + e.cents),
                          scheme.outlineVariant,
                        ),
                      ]
                    : slices;

                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragEnd: (d) =>
                      _swipeAccount(accounts, d.primaryVelocity ?? 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(ic(Icons.chevron_left)),
                            onPressed: () =>
                                setState(() => _period = _period.previous),
                          ),
                          Expanded(
                            child: Text(
                              '${monthNames[_period.month - 1]} ${_period.year}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            icon: Icon(ic(Icons.chevron_right)),
                            onPressed: () =>
                                setState(() => _period = _period.next),
                          ),
                        ],
                      ),
                      if (accounts.length > 1)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: const Text('Tutti'),
                                  selected: _accountId == null,
                                  onSelected: (_) =>
                                      setState(() => _accountId = null),
                                ),
                              ),
                              for (final a in accounts)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(a.name),
                                    selected: _accountId == a.id,
                                    onSelected: (on) => setState(
                                      () => _accountId = on ? a.id : null,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      // Due righe di schede colorate: tre voci sopra, residuo e messo da parte sotto.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        child: Column(
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _stat(
                                    'Entrate',
                                    formatCents(income),
                                    Colors.blue,
                                  ),
                                  const SizedBox(width: 8),
                                  _stat(
                                    'Uscite',
                                    formatCents(totalExp),
                                    Colors.red,
                                    sub: totalBudget > 0
                                        ? 'su ${formatCents(totalBudget)}'
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  _stat(
                                    'Uscite previste',
                                    formatCents(plannedExp),
                                    Colors.orange,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _stat(
                                  'Residuo del mese',
                                  '${diff > 0 ? '+' : ''}${formatCents(diff)}',
                                  diff < 0 ? Colors.red : Colors.green,
                                  big: true,
                                  solid: diff < 0,
                                ),
                                const SizedBox(width: 8),
                                _stat(
                                  'Messo da parte',
                                  formatCents(setAside),
                                  Colors.deepPurple,
                                  big: true,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (shown.isNotEmpty)
                        SpendingPie(slices: shown, format: formatCents),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.only(bottom: 32),
                          children: [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: Text('Uscite per categoria'),
                            ),
                            // Le categorie a zero restano nascoste, salvo quelle con un budget impostato.
                            for (final c in expCats)
                              if (sum('expense', c.id) > 0 ||
                                  (budgets[c.id]?.amountCents ?? 0) > 0)
                                _row(
                                  c,
                                  sum('expense', c.id),
                                  budgets[c.id],
                                  scheme,
                                  colorOf[c.id]!,
                                ),
                            if (uncategorizedExp > 0)
                              ListTile(
                                title: const Text('Senza categoria'),
                                trailing: Text(formatCents(uncategorizedExp)),
                              ),
                            const Divider(),
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: Text('Entrate per categoria'),
                            ),
                            for (final c in incCats)
                              if (incomeOf(c.id) > 0)
                                ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        (categoryColor(c) ?? scheme.primary)
                                            .withValues(alpha: .14),
                                    child: categoryGlyph(
                                      c,
                                      color: categoryColor(c) ?? scheme.primary,
                                    ),
                                  ),
                                  title: Text(c.name),
                                  subtitle: plannedNote(c.id),
                                  trailing: Text(formatCents(incomeOf(c.id))),
                                ),
                            if (incomeOf(null) > 0)
                              ListTile(
                                title: const Text('Senza categoria'),
                                subtitle: plannedNote(null),
                                trailing: Text(formatCents(incomeOf(null))),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Swipe sul telefono: a sinistra passa al conto dopo, a destra a quello prima
  /// (ordine: "Tutti" e poi i conti del report).
  void _swipeAccount(List<Account> accounts, double velocity) {
    if (velocity.abs() < 250 || accounts.length < 2) return;
    final cur = _accountId == null
        ? 0
        : accounts.indexWhere((a) => a.id == _accountId) + 1;
    final next = (cur + (velocity < 0 ? 1 : -1)).clamp(0, accounts.length);
    if (next == cur) return;
    setState(() => _accountId = next == 0 ? null : accounts[next - 1].id);
  }

  /// Una cifra del riepilogo, su una scheda tinta del colore [base].
  Widget _stat(
    String label,
    String value,
    MaterialColor base, {
    String? sub,
    bool big = false,
    bool solid = false,
  }) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final small = theme.textTheme.bodySmall;
    // Scheda piena (testo bianco) per un allarme, come il residuo negativo.
    final strong = solid
        ? Colors.white
        : (dark ? base.shade200 : base.shade800);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: solid
              ? base.shade700
              : base.withValues(alpha: dark ? .22 : .14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: small?.copyWith(color: strong),
                maxLines: 1,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: big ? 16 : 14,
                  color: strong,
                ),
              ),
            ),
            if (sub != null)
              Text(sub, style: small?.copyWith(color: strong), maxLines: 1),
          ],
        ),
      ),
    );
  }

  Widget _row(Category c, int spent, Budget? b, ColorScheme scheme, Color cc) {
    final budget = b?.amountCents ?? 0;
    final over = budget > 0 && spent > budget;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: cc.withValues(alpha: .14),
        child: categoryGlyph(c, color: cc),
      ),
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
        budget > 0
            ? '${formatCents(spent)} / ${formatCents(budget)}'
            : formatCents(spent),
        style: TextStyle(
          color: over ? scheme.error : null,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () => _editBudget(c, b),
    );
  }
}
