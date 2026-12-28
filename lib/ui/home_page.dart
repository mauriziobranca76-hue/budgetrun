import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/money.dart';
import '../core/period.dart';
import '../core/summary.dart';
import '../data/database.dart';
import '../main.dart';
import 'app_theme.dart';
import 'category_icons.dart';
import 'accounts_page.dart';
import 'budget_page.dart';
import 'search_page.dart';
import 'settings_page.dart';
import 'sync_page.dart';
import 'tx_form.dart';
import 'app_icons.dart';
import '../update/update_state.dart';

TxKind kindOf(String s) => TxKind.values.firstWhere((k) => k.name == s);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Period? _period;
  bool _calendar = false;
  int _startDayCache = AppDatabase.defaultStartDay;
  DateTime? _day; // giorno selezionato nella vista calendario
  final Set<String> _selected = {}; // vuoto = tutti i conti
  Map<String, Category> _cats = {}; // per icone e colori delle categorie

  @override
  void initState() {
    super.initState();
    // All'apertura mostra il conto predefinito scelto nelle impostazioni.
    db.defaultAccount().then((id) {
      if (id != null && mounted && _selected.isEmpty)
        setState(() => _selected.add(id));
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: db.watchStartDay(),
      initialData: AppDatabase.defaultStartDay,
      builder: (context, daySnap) {
        final startDay = daySnap.data!;
        _startDayCache = startDay;
        final period =
            _period ?? Period.forDate(DateTime.now(), startDay: startDay);
        return StreamBuilder<List<Account>>(
          stream: db.watchAccounts(),
          builder: (context, accSnap) {
            final accounts = accSnap.data ?? const <Account>[];
            return StreamBuilder<List<Category>>(
              stream: db.watchCategories(),
              builder: (context, catSnap) {
                _cats = {
                  for (final c in catSnap.data ?? const <Category>[]) c.id: c,
                };
                return StreamBuilder<List<Transaction>>(
                  stream: db.watchTransactions(),
                  builder: (context, txSnap) {
                    final all = txSnap.data ?? const <Transaction>[];
                    return _scaffold(context, startDay, period, accounts, all);
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _scaffold(
    BuildContext context,
    int startDay,
    Period period,
    List<Account> accounts,
    List<Transaction> all,
  ) {
    final scope = _selected
        .where((id) => accounts.any((a) => a.id == id))
        .toSet();
    final lite = all
        .map(
          (t) => TxLite(
            kind: kindOf(t.kind),
            accountId: t.accountId,
            toAccountId: t.toAccountId,
            amountCents: t.amountCents,
            period: t.period,
            date: t.date,
            planned: t.planned,
            saving: t.saving,
          ),
        )
        .toList();
    final summary = summarize(lite, period: period.key, selected: scope);
    final visible = all.where((t) {
      if (t.period != period.key) return false;
      if (scope.isEmpty) return true;
      return scope.contains(t.accountId) ||
          (t.toAccountId != null && scope.contains(t.toAccountId));
    }).toList();
    final names = {for (final a in accounts) a.id: a.name};

    return Scaffold(
      appBar: AppBar(
        title: const Text('BudgetRun'),
        actions: [
          ListenableBuilder(
            listenable: sync,
            builder: (context, _) => IconButton(
              tooltip: sync.signedIn ? 'Sincronizza ora' : 'Sincronizzazione',
              icon: sync.syncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      !sync.signedIn
                          ? ic(Icons.cloud_off_outlined)
                          : (sync.error != null
                                ? ic(Icons.cloud_sync_outlined)
                                : ic(Icons.cloud_done_outlined)),
                      color: sync.error != null
                          ? Theme.of(context).colorScheme.error
                          : null,
                    ),
              onPressed: () {
                if (sync.signedIn) {
                  sync.syncNow();
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SyncPage()),
                  );
                }
              },
            ),
          ),
          IconButton(
            tooltip: 'Cerca movimenti',
            icon: Icon(ic(Icons.search)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchPage()),
            ),
          ),
          IconButton(
            tooltip: _calendar ? 'Vista elenco' : 'Vista calendario',
            icon: Icon(
              _calendar ? ic(Icons.view_list) : ic(Icons.calendar_month),
            ),
            onPressed: () => setState(() => _calendar = !_calendar),
          ),
          IconButton(
            tooltip: 'Budget e report',
            icon: Icon(ic(Icons.pie_chart_outline)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BudgetPage(
                  period: period,
                  startDay: startDay,
                  accountId: _selected.length == 1 ? _selected.first : null,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Conti',
            icon: Icon(ic(Icons.account_balance_wallet_outlined)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AccountsPage()),
            ),
          ),
          IconButton(
            tooltip: 'Impostazioni',
            icon: Icon(ic(Icons.settings_outlined)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: Icon(ic(Icons.add)),
        label: const Text('Movimento'),
        onPressed: accounts.isEmpty
            ? null
            : () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      TxForm(startDay: startDay, defaultPeriod: period),
                ),
              ),
      ),
      // Periodo, conti e saldo restano fermi: scorrono solo i movimenti.
      // Su schermo largo stanno in un pannello a sinistra e i movimenti a destra.
      body: Column(
        children: [
          const UpdateBanner(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final listChildren = <Widget>[
                  if (_calendar)
                    ..._calendarSection(
                      context,
                      period,
                      startDay,
                      visible,
                      names,
                    )
                  else ...[
                    if (visible.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text('Nessun movimento in questo periodo'),
                        ),
                      ),
                    for (final t in visible)
                      _txTile(context, t, names, startDay, period),
                  ],
                ];
                if (box.maxWidth >= 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 400,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              _periodBar(period, startDay),
                              _accountChips(accounts, scope, lite),
                              _summaryCard(summary, accounts, scope, lite),
                              _confirmDueBar(visible),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 820),
                            child: ListView(
                              padding: const EdgeInsets.only(
                                bottom: 96,
                                top: 4,
                              ),
                              children: listChildren,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }
                // Telefono: periodo e conti restano fermi; la scheda del saldo si comprime scorrendo.
                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragEnd: (d) =>
                      _swipeAccount(accounts, d.primaryVelocity ?? 0),
                  child: Column(
                    children: [
                      _periodBar(period, startDay),
                      _accountChips(accounts, scope, lite),
                      Expanded(
                        child: CustomScrollView(
                          slivers: [
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: _SummaryHeader(
                                maxH: _summaryExtent(summary) + 12,
                                builder: (t) => _summaryCard(
                                  summary,
                                  accounts,
                                  scope,
                                  lite,
                                  t: t,
                                ),
                              ),
                            ),
                            SliverToBoxAdapter(child: _confirmDueBar(visible)),
                            SliverPadding(
                              padding: const EdgeInsets.only(
                                bottom: 96,
                                top: 4,
                              ),
                              sliver: SliverList(
                                delegate: SliverChildListDelegate(listChildren),
                              ),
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
        ],
      ),
    );
  }

  /// Swipe sul telefono: a sinistra passa al conto dopo, a destra a quello prima
  /// (l'ordine è "Tutti" e poi i conti, come le schede).
  void _swipeAccount(List<Account> accounts, double velocity) {
    if (velocity.abs() < 250 || accounts.isEmpty) return;
    final cur = _selected.isEmpty
        ? 0
        : accounts.indexWhere((a) => a.id == _selected.first) + 1;
    final next = (cur + (velocity < 0 ? 1 : -1)).clamp(0, accounts.length);
    if (next == cur) return;
    setState(() {
      _selected.clear();
      if (next > 0) _selected.add(accounts[next - 1].id);
    });
  }

  /// Barra "Conferma tutti": i previsti del periodo la cui data è già arrivata.
  Widget _confirmDueBar(List<Transaction> visible) {
    final n = DateTime.now();
    final end = DateTime(n.year, n.month, n.day, 23, 59, 59);
    final due = visible
        .where((t) => t.planned && !t.date.isAfter(end))
        .toList();
    if (due.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Card(
        color: Theme.of(context).colorScheme.tertiaryContainer,
        child: ListTile(
          leading: Icon(ic(Icons.event_available)),
          title: Text(
            due.length == 1
                ? '1 movimento da confermare'
                : '${due.length} movimenti da confermare',
          ),
          subtitle: const Text(
            'La loro data è arrivata. Conferma, poi correggi il saldo se serve.',
          ),
          trailing: FilledButton(
            onPressed: () async {
              for (final t in due) {
                await db.confirmTransaction(t.id);
              }
              if (!mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('${due.length} confermati'),
                    action: SnackBarAction(
                      label: 'Annulla',
                      onPressed: () async {
                        for (final t in due) {
                          await db.unconfirmTransaction(t.id);
                        }
                      },
                    ),
                  ),
                );
            },
            child: const Text('Conferma tutti'),
          ),
        ),
      ),
    );
  }

  Widget _periodBar(Period period, int startDay) {
    final df = DateFormat('d MMM', 'it_IT');
    final from = period.start(startDay: startDay),
        to = period.end(startDay: startDay);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          IconButton(
            icon: Icon(ic(Icons.chevron_left)),
            onPressed: () => setState(() => _period = period.previous),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _pickPeriod(period),
              borderRadius: BorderRadius.circular(8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${monthNames[period.month - 1]} ${period.year}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Icon(ic(Icons.arrow_drop_down)),
                    ],
                  ),
                  Text(
                    '${df.format(from)} – ${df.format(to)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: Icon(ic(Icons.chevron_right)),
            onPressed: () => setState(() => _period = period.next),
          ),
        ],
      ),
    );
  }

  /// Salta a un mese qualsiasi (anno con le frecce, mese con i chip).
  Future<void> _pickPeriod(Period cur) async {
    var year = cur.year;
    final picked = await showDialog<Period>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setS) => AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(ic(Icons.chevron_left)),
                onPressed: () => setS(() => year--),
              ),
              Text('$year'),
              IconButton(
                icon: Icon(ic(Icons.chevron_right)),
                onPressed: () => setS(() => year++),
              ),
            ],
          ),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var m = 1; m <= 12; m++)
                ChoiceChip(
                  label: Text(monthNames[m - 1].substring(0, 3)),
                  selected: year == cur.year && m == cur.month,
                  onSelected: (_) => Navigator.pop(d, Period(year, m)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(
                d,
                Period.forDate(DateTime.now(), startDay: _startDayCache),
              ),
              child: const Text('Periodo attuale'),
            ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _period = picked);
  }

  Widget _accountChips(
    List<Account> accounts,
    Set<String> scope,
    List<TxLite> lite,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('Tutti'),
              selected: scope.isEmpty,
              onSelected: (_) => setState(_selected.clear),
            ),
          ),
          for (final a in accounts)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                // Tenendo premuto un conto si modifica (nome, saldo) senza lasciare la home.
                onLongPress: () => AccountsPage.edit(
                  context,
                  a,
                  accountBalance(
                    a.id,
                    a.initialCents,
                    lite,
                    asOf: DateTime.now(),
                  ),
                ),
                child: FilterChip(
                  label: Text(a.name),
                  selected: scope.contains(a.id),
                  // Un conto alla volta: sceglierne uno deseleziona gli altri; toccarlo di nuovo torna a "Tutti".
                  onSelected: (on) => setState(() {
                    _selected.clear();
                    if (on) _selected.add(a.id);
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Altezza della scheda saldo aperta (serve alla versione che si comprime scorrendo).
  double _summaryExtent(PeriodSummary s) =>
      250 +
      (s.plannedExpenseCents != 0 || s.plannedIncomeCents != 0 ? 54 : 0) +
      (s.transferInCents != 0 || s.transferOutCents != 0 ? 26 : 0);

  /// Scheda del saldo. Con [t] (0 = aperta, 1 = compressa) mostra la versione che si riduce al solo saldo.
  Widget _summaryCard(
    PeriodSummary s,
    List<Account> accounts,
    Set<String> scope,
    List<TxLite> lite, {
    double? t,
  }) {
    final good = s.isPositive;
    final shown = accounts.where((a) => scope.isEmpty || scope.contains(a.id));
    final balance = shown.fold<int>(
      0,
      (sum, a) =>
          sum +
          accountBalance(a.id, a.initialCents, lite, asOf: DateTime.now()),
    );
    // Il saldo dei conti selezionati: i giroconti tra conti nel perimetro si annullano da soli.
    const onHero = Colors.white;
    final onHeroSoft = Colors.white.withValues(alpha: .78);
    final pillBg = Colors.white.withValues(alpha: .18);

    Widget flow(
      IconData icon,
      String label,
      int cents, {
      bool soft = false,
    }) => Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: pillBg, shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: onHero),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: onHeroSoft)),
              Text(
                formatCents(cents),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: soft ? onHeroSoft : onHero,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final expanded = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                shown.length == 1
                    ? 'Saldo di ${shown.first.name}'
                    : 'Saldo di tutti i conti',
                style: TextStyle(
                  color: onHeroSoft,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (shown.length == 1)
              IconButton(
                tooltip: 'Modifica "${shown.first.name}" / correggi saldo',
                visualDensity: VisualDensity.compact,
                icon: Icon(ic(Icons.edit_outlined), size: 18, color: onHero),
                onPressed: () => AccountsPage.edit(
                  context,
                  shown.first,
                  accountBalance(
                    shown.first.id,
                    shown.first.initialCents,
                    lite,
                    asOf: DateTime.now(),
                  ),
                ),
              ),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatCents(balance),
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w800,
              color: onHero,
              letterSpacing: -.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                good ? ic(Icons.trending_up) : ic(Icons.trending_down),
                color: onHero,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '${good ? 'Mese in positivo' : 'Mese in negativo'}  ${formatCents(s.projectedNetCents)}',
                style: const TextStyle(
                  color: onHero,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            flow(ic(Icons.south_west), 'Entrate', s.incomeCents),
            flow(ic(Icons.north_east), 'Uscite', s.expenseCents),
          ],
        ),
        if (s.plannedExpenseCents != 0 || s.plannedIncomeCents != 0) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              flow(
                ic(Icons.schedule),
                'Entrate previste',
                s.plannedIncomeCents,
                soft: true,
              ),
              flow(
                ic(Icons.schedule),
                'Uscite previste',
                s.plannedExpenseCents,
                soft: true,
              ),
            ],
          ),
        ],
        if (s.transferInCents != 0 || s.transferOutCents != 0) ...[
          const SizedBox(height: 10),
          Text(
            'Giroconti: +${formatCents(s.transferInCents)} / −${formatCents(s.transferOutCents)} (non contano nel mese)',
            style: TextStyle(color: onHeroSoft, fontSize: 11),
          ),
        ],
      ],
    );

    final compact = Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shown.length == 1
                    ? 'Saldo di ${shown.first.name}'
                    : 'Saldo di tutti i conti',
                style: TextStyle(color: onHeroSoft, fontSize: 11),
              ),
              Text(
                formatCents(balance),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: onHero,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                good ? ic(Icons.trending_up) : ic(Icons.trending_down),
                color: onHero,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                formatCents(s.projectedNetCents),
                style: const TextStyle(
                  color: onHero,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final p = t ?? 0.0;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      padding: EdgeInsets.symmetric(
        horizontal: 20 - 4 * p,
        vertical: t == null ? 20 : 20 - 8 * p,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: balance < 0
              ? const [Color(0xFF9F1239), Color(0xFFE11D48)]
              : [activePalette.gradientDark, activePalette.gradientLight],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: t == null
          ? expanded
          : Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Aperta: sfuma e si sposta man mano che si scorre.
                Opacity(
                  opacity: (1 - p * 1.8).clamp(0.0, 1.0),
                  child: IgnorePointer(
                    ignoring: p > .4,
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      maxHeight: double.infinity,
                      child: expanded,
                    ),
                  ),
                ),
                // Compressa: solo il saldo.
                Positioned.fill(
                  child: Opacity(
                    opacity: ((p - .45) * 2.2).clamp(0.0, 1.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: compact,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  /// Ogni movimento in una scheda arrotondata.
  Widget _txTile(
    BuildContext context,
    Transaction t,
    Map<String, String> names,
    int startDay,
    Period period,
  ) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
    clipBehavior: Clip.antiAlias,
    child: _txTileBody(context, t, names, startDay, period),
  );

  Widget _txTileBody(
    BuildContext context,
    Transaction t,
    Map<String, String> names,
    int startDay,
    Period period,
  ) {
    final k = kindOf(t.kind);
    final scheme = Theme.of(context).colorScheme;
    final (icon, color, sign) = switch (k) {
      TxKind.income => (ic(Icons.south_west), Colors.green.shade700, '+'),
      TxKind.expense => (ic(Icons.north_east), scheme.error, '−'),
      TxKind.transfer => (ic(Icons.swap_horiz), scheme.primary, ''),
    };
    final where = k == TxKind.transfer
        ? '${names[t.accountId] ?? '?'} → ${names[t.toAccountId] ?? '?'}'
        : names[t.accountId] ?? '?';
    final cat = _cats[t.categoryId];
    final catIcon = k == TxKind.transfer ? null : categoryIconData(cat);
    final catColor = k == TxKind.transfer ? null : categoryColor(cat);
    final moved = t.period != Period.forDate(t.date, startDay: startDay).key;
    final now = DateTime.now();
    final due =
        t.planned &&
        !t.date.isAfter(
          DateTime(now.year, now.month, now.day, 23, 59, 59),
        ); // data arrivata
    final tile = ListTile(
      tileColor: t.planned
          ? scheme.surfaceContainerHighest.withValues(alpha: .55)
          : null,
      // Stessa icona della categoria anche per i movimenti previsti: li distingue il grigio e la trasparenza.
      leading: CircleAvatar(
        backgroundColor: t.planned
            ? scheme.outline.withValues(alpha: .15)
            : (catColor ?? color).withValues(alpha: .12),
        child: (emojiOf(cat) != null && k != TxKind.transfer)
            ? categoryGlyph(cat, color: t.planned ? scheme.outline : color)
            : Icon(
                catIcon ?? icon,
                color: t.planned ? scheme.outline : (catColor ?? color),
              ),
      ),
      title: Text(
        t.note.isEmpty ? (k == TxKind.transfer ? 'Giroconto' : where) : t.note,
      ),
      subtitle: Text(
        '${DateFormat('EEE d MMM', 'it_IT').format(t.date)} · $where${cat != null ? ' · ${cat.name}' : ''}${moved ? ' · fuori periodo' : ''}'
        '${t.planned ? (due ? ' · DA CONFERMARE' : ' · previsto') : ''}',
      ),
      trailing: t.planned
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$sign${formatCents(t.amountCents)}',
                  style: TextStyle(
                    color: scheme.outline,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  tooltip: 'Conferma: è avvenuto',
                  icon: Icon(
                    ic(Icons.check_circle_outline),
                    color: due ? Colors.green.shade700 : scheme.outline,
                  ),
                  onPressed: () {
                    db.confirmTransaction(t.id);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: const Text('Movimento confermato'),
                          action: SnackBarAction(
                            label: 'Annulla',
                            onPressed: () => db.unconfirmTransaction(t.id),
                          ),
                        ),
                      );
                  },
                ),
              ],
            )
          : Text(
              '$sign${formatCents(t.amountCents)}',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              TxForm(startDay: startDay, defaultPeriod: period, existing: t),
        ),
      ),
      // Tenendo premuto un movimento confermato lo riporti a "previsto" (conferma data per sbaglio).
      onLongPress: t.planned
          ? null
          : () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: const Text('Riportare a previsto?'),
                  content: const Text(
                    'Il movimento non conterà più in entrate, uscite e saldo finché non lo confermi di nuovo.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(d, false),
                      child: const Text('No'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(d, true),
                      child: const Text('Riporta a previsto'),
                    ),
                  ],
                ),
              );
              if (ok == true) await db.unconfirmTransaction(t.id);
            },
    );
    // Previsti: più trasparenti (meno ancora quelli già da confermare, che richiedono un'azione).
    return t.planned ? Opacity(opacity: due ? .85 : .6, child: tile) : tile;
  }

  List<Widget> _calendarSection(
    BuildContext context,
    Period period,
    int startDay,
    List<Transaction> visible,
    Map<String, String> names,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final from = period.start(startDay: startDay),
        to = period.end(startDay: startDay);
    final days = <DateTime>[];
    for (
      var d = from;
      !d.isAfter(to);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      days.add(d);
    }
    String key(DateTime d) => '${d.year}-${d.month}-${d.day}';

    final inc = <String, int>{},
        exp = <String, int>{},
        other = <String, bool>{},
        plannedDays = <String>{};
    for (final t in visible) {
      final k = key(t.date);
      if (t.planned) {
        if (t.kind != 'transfer') plannedDays.add(k);
        continue; // i previsti non entrano nei totali del giorno
      }
      if (t.kind == 'income') inc[k] = (inc[k] ?? 0) + t.amountCents;
      if (t.kind == 'expense') exp[k] = (exp[k] ?? 0) + t.amountCents;
      if (t.kind == 'transfer') other[k] = true;
    }

    final today = DateTime.now();
    bool inRange(DateTime d) => !d.isBefore(from) && !d.isAfter(to);
    var sel = _day;
    if (sel == null || !inRange(sel)) sel = inRange(today) ? today : from;
    final selKey = key(sel);
    final dayTxs = visible.where((t) => key(t.date) == selKey).toList();
    final weekdays = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
    final monthAbbr = DateFormat('MMM', 'it_IT');

    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            for (final w in weekdays)
              Expanded(
                child: Center(
                  child: Text(w, style: Theme.of(context).textTheme.labelSmall),
                ),
              ),
          ],
        ),
      ),
      GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        childAspectRatio: 0.85,
        children: [
          for (var i = 0; i < from.weekday - 1; i++) const SizedBox.shrink(),
          for (final d in days)
            Builder(
              builder: (context) {
                final k = key(d);
                final isSel = k == selKey;
                final isToday = k == key(today);
                final net = (inc[k] ?? 0) - (exp[k] ?? 0);
                final has =
                    inc.containsKey(k) ||
                    exp.containsKey(k) ||
                    other.containsKey(k);
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _day = d),
                  child: Container(
                    margin: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(
                      color: isSel ? scheme.primaryContainer : null,
                      border: isToday
                          ? Border.all(color: scheme.primary, width: 1.5)
                          : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          d.day == 1 || d == from
                              ? '${d.day} ${monthAbbr.format(d)}'
                              : '${d.day}',
                          style: TextStyle(
                            fontSize: d.day == 1 || d == from ? 10 : 13,
                            fontWeight: isSel ? FontWeight.bold : null,
                          ),
                        ),
                        if (has && (inc.containsKey(k) || exp.containsKey(k)))
                          Text(
                            '${net >= 0 ? '+' : '−'}${(net.abs() / 100).round()}',
                            style: TextStyle(
                              fontSize: 10,
                              color: net >= 0
                                  ? Colors.green.shade700
                                  : scheme.error,
                            ),
                          )
                        else if (has)
                          Icon(
                            ic(Icons.swap_horiz),
                            size: 11,
                            color: scheme.primary,
                          )
                        else if (plannedDays.contains(k))
                          Icon(
                            ic(Icons.schedule),
                            size: 11,
                            color: scheme.outline,
                          )
                        else
                          const SizedBox(height: 12),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      const Divider(),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Text(
          DateFormat('EEEE d MMMM', 'it_IT').format(sel),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      if (dayTxs.isEmpty)
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Nessun movimento in questo giorno'),
        ),
      for (final t in dayTxs) _txTile(context, t, names, startDay, period),
      Padding(
        padding: const EdgeInsets.all(12),
        child: OutlinedButton.icon(
          icon: Icon(ic(Icons.add)),
          label: Text(
            'Aggiungi movimento il ${DateFormat('d MMM', 'it_IT').format(sel)}',
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TxForm(
                startDay: startDay,
                defaultPeriod: period,
                initialDate: sel,
              ),
            ),
          ),
        ),
      ),
    ];
  }
}

/// Intestazione fissa che si comprime scorrendo: da scheda piena a sola riga con il saldo.
class _SummaryHeader extends SliverPersistentHeaderDelegate {
  _SummaryHeader({required this.maxH, required this.builder});

  final double maxH;
  final Widget Function(double t) builder;
  static const minH = 72.0;

  @override
  double get maxExtent => maxH;

  @override
  double get minExtent => minH;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => builder((shrinkOffset / (maxH - minH)).clamp(0.0, 1.0));

  @override
  bool shouldRebuild(covariant _SummaryHeader oldDelegate) => true;
}
