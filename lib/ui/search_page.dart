import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/money.dart';
import '../core/period.dart';
import '../data/database.dart';
import '../data/search.dart';
import '../main.dart';
import 'category_icons.dart';
import 'tx_form.dart';
import 'app_icons.dart';

/// Ricerca dei movimenti con testo libero, filtri e importo indicativo.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _text = TextEditingController();
  final _amount = TextEditingController();
  String? _accountId, _categoryId, _kind;
  DateTimeRange? _range;
  double _tolerance = 0.10;
  bool _includePlanned = true;
  bool _filtersOpen = true;

  @override
  void dispose() {
    _text.dispose();
    _amount.dispose();
    super.dispose();
  }

  SearchFilters get _filters => SearchFilters(
    text: _text.text,
    accountId: _accountId,
    categoryId: _categoryId,
    kind: _kind,
    from: _range?.start,
    to: _range?.end,
    amountCents: _amount.text.trim().isEmpty ? null : parseCents(_amount.text),
    tolerance: _tolerance,
    includePlanned: _includePlanned,
  );

  void _reset() => setState(() {
    _text.clear();
    _amount.clear();
    _accountId = _categoryId = _kind = null;
    _range = null;
    _tolerance = 0.10;
    _includePlanned = true;
  });

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMM y', 'it_IT');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cerca movimenti'),
        actions: [TextButton(onPressed: _reset, child: const Text('Azzera'))],
      ),
      body: StreamBuilder<List<Account>>(
        stream: db.watchAccounts(),
        builder: (context, aSnap) => StreamBuilder<List<Category>>(
          stream: db.watchCategories(),
          builder: (context, cSnap) => StreamBuilder<List<Transaction>>(
            stream: db.watchTransactions(),
            builder: (context, tSnap) {
              final accounts = aSnap.data ?? const <Account>[];
              final cats = cSnap.data ?? const <Category>[];
              final accNames = {for (final a in accounts) a.id: a.name};
              final catNames = {for (final c in cats) c.id: c.name};
              final results = searchTransactions(
                tSnap.data ?? const [],
                _filters,
                accountNames: accNames,
                categoryNames: catNames,
              );
              var exp = 0, inc = 0;
              for (final t in results) {
                if (t.kind == 'expense') exp += t.amountCents;
                if (t.kind == 'income') inc += t.amountCents;
              }
              final scheme = Theme.of(context).colorScheme;
              final catList = cats
                  .where(
                    (c) =>
                        _kind == null || _kind == 'transfer' || c.kind == _kind,
                  )
                  .toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: TextField(
                      controller: _text,
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Cerca in note, categorie e conti',
                        prefixIcon: Icon(ic(Icons.search)),
                        suffixIcon: IconButton(
                          tooltip: _filtersOpen
                              ? 'Nascondi filtri'
                              : 'Mostra filtri',
                          icon: Icon(
                            _filtersOpen
                                ? ic(Icons.filter_list_off)
                                : ic(Icons.filter_list),
                          ),
                          onPressed: () =>
                              setState(() => _filtersOpen = !_filtersOpen),
                        ),
                      ),
                    ),
                  ),
                  if (_filtersOpen)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Column(
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final (v, label) in const [
                                (null, 'Tutti'),
                                ('expense', 'Uscite'),
                                ('income', 'Entrate'),
                                ('transfer', 'Giroconti'),
                              ])
                                ChoiceChip(
                                  label: Text(label),
                                  selected: _kind == v,
                                  onSelected: (_) => setState(() {
                                    _kind = v;
                                    _categoryId = null;
                                  }),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String?>(
                                  initialValue: _accountId,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Conto',
                                    isDense: true,
                                  ),
                                  items: [
                                    const DropdownMenuItem<String?>(
                                      value: null,
                                      child: Text('Tutti'),
                                    ),
                                    for (final a in accounts)
                                      DropdownMenuItem<String?>(
                                        value: a.id,
                                        child: Text(a.name),
                                      ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _accountId = v),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: DropdownButtonFormField<String?>(
                                  key: ValueKey('cat-$_kind'),
                                  initialValue: _categoryId,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Categoria',
                                    isDense: true,
                                  ),
                                  items: [
                                    const DropdownMenuItem<String?>(
                                      value: null,
                                      child: Text('Tutte'),
                                    ),
                                    for (final c in catList)
                                      DropdownMenuItem<String?>(
                                        value: c.id,
                                        child: categoryLabel(context, c),
                                      ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _categoryId = v),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _amount,
                                  onChanged: (_) => setState(() {}),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: const InputDecoration(
                                    labelText: 'Importo circa',
                                    suffixText: '€',
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 120,
                                child: DropdownButtonFormField<double>(
                                  initialValue: _tolerance,
                                  decoration: const InputDecoration(
                                    labelText: 'Margine',
                                    isDense: true,
                                  ),
                                  items: [
                                    for (final t in const [
                                      0.0,
                                      0.05,
                                      0.10,
                                      0.25,
                                      0.50,
                                    ])
                                      DropdownMenuItem(
                                        value: t,
                                        child: Text(
                                          t == 0
                                              ? 'Esatto'
                                              : '± ${(t * 100).round()}%',
                                        ),
                                      ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _tolerance = v ?? 0.10),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: Icon(ic(Icons.date_range), size: 18),
                                  label: Text(
                                    _range == null
                                        ? 'Qualsiasi data'
                                        : '${df.format(_range!.start)} – ${df.format(_range!.end)}',
                                  ),
                                  onPressed: () async {
                                    final r = await showDateRangePicker(
                                      context: context,
                                      firstDate: DateTime(2000),
                                      lastDate: DateTime(2100),
                                      initialDateRange: _range,
                                    );
                                    if (r != null) setState(() => _range = r);
                                  },
                                ),
                              ),
                              if (_range != null)
                                IconButton(
                                  tooltip: 'Togli date',
                                  icon: Icon(ic(Icons.close)),
                                  onPressed: () =>
                                      setState(() => _range = null),
                                ),
                            ],
                          ),
                          SwitchListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Includi i movimenti previsti'),
                            value: _includePlanned,
                            onChanged: (v) =>
                                setState(() => _includePlanned = v),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            results.length == 1
                                ? '1 risultato'
                                : '${results.length} risultati',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          'Uscite ${formatCents(exp)}',
                          style: TextStyle(
                            color: scheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Entrate ${formatCents(inc)}',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: results.isEmpty
                        ? const Center(child: Text('Nessun movimento trovato'))
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: results.length > 300
                                ? 300
                                : results.length,
                            itemBuilder: (context, i) {
                              final t = results[i];
                              final isIn = t.kind == 'income';
                              final isTr = t.kind == 'transfer';
                              final color = isTr
                                  ? scheme.primary
                                  : (isIn
                                        ? Colors.green.shade700
                                        : scheme.error);
                              final where = isTr
                                  ? '${accNames[t.accountId] ?? '?'} → ${accNames[t.toAccountId] ?? '?'}'
                                  : (accNames[t.accountId] ?? '?');
                              final cat = catNames[t.categoryId];
                              final catObj = cats
                                  .where((c) => c.id == t.categoryId)
                                  .firstOrNull;
                              final icoColor =
                                  (isTr ? null : categoryColor(catObj)) ??
                                  color;
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 3,
                                ),
                                child: ListTile(
                                  leading: (!isTr && emojiOf(catObj) != null)
                                      ? categoryGlyph(
                                          catObj,
                                          color: t.planned
                                              ? Theme.of(context)
                                                    .colorScheme
                                                    .outline
                                              : icoColor,
                                        )
                                      : Icon(
                                          ((isTr
                                                  ? null
                                                  : categoryIconData(catObj)) ??
                                              (isTr
                                                  ? ic(Icons.swap_horiz)
                                                  : (isIn
                                                        ? ic(Icons.south_west)
                                                        : ic(
                                                            Icons.north_east,
                                                          )))),
                                          color: t.planned
                                              ? Theme.of(context)
                                                    .colorScheme
                                                    .outline
                                              : icoColor,
                                        ),
                                  title: Text(
                                    t.note.isEmpty ? (cat ?? where) : t.note,
                                  ),
                                  subtitle: Text(
                                    '${DateFormat('d MMM y', 'it_IT').format(t.date)} · $where${cat != null ? ' · $cat' : ''}${t.planned ? ' · previsto' : ''}',
                                  ),
                                  trailing: Text(
                                    '${isTr ? '' : (isIn ? '+' : '−')}${formatCents(t.amountCents)}',
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onTap: () async {
                                    final startDay = await db
                                        .watchStartDay()
                                        .first;
                                    if (!context.mounted) return;
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => TxForm(
                                          startDay: startDay,
                                          defaultPeriod: Period.forDate(
                                            t.date,
                                            startDay: startDay,
                                          ),
                                          existing: t,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                  if (results.length > 300)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'Mostrati i primi 300: restringi la ricerca.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
