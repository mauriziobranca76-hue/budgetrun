import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/money.dart';
import '../core/period.dart';
import '../core/summary.dart';
import '../data/database.dart';
import '../data/seed.dart';
import '../main.dart';
import 'app_icons.dart';
import 'category_icons.dart';

class TxForm extends StatefulWidget {
  const TxForm({
    super.key,
    required this.startDay,
    required this.defaultPeriod,
    this.existing,
    this.initialDate,
    this.initialKind,
    this.onSaved,
  });

  final int startDay;
  final Period defaultPeriod;
  final Transaction? existing;

  /// Tipo proposto per un nuovo movimento (es. dal widget del telefono).
  final TxKind? initialKind;

  /// Chiamata dopo il salvataggio (il widget la usa per tornare alla schermata di prima).
  final VoidCallback? onSaved;

  /// Data proposta per un nuovo movimento (es. il giorno toccato nel calendario).
  final DateTime? initialDate;

  @override
  State<TxForm> createState() => _TxFormState();
}

class _TxFormState extends State<TxForm> {
  late TxKind _kind;
  late DateTime _date;
  Period? _manualPeriod; // null = calcolato dalla data
  bool _planned = false, _plannedTouched = false;
  bool _saving = false; // giroconto messo da parte (risparmio/investimento)

  static bool _isFuture(DateTime d) {
    final n = DateTime.now();
    return d.isAfter(DateTime(n.year, n.month, n.day, 23, 59, 59));
  }

  String? _accountId, _toAccountId, _categoryId;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  List<Account> _accounts = [];
  List<Category> _categories = [];

  Period get _period =>
      _manualPeriod ?? Period.forDate(_date, startDay: widget.startDay);

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    if (t != null) {
      _kind = TxKind.values.firstWhere((k) => k.name == t.kind);
      _date = t.date;
      _planned = t.planned;
      _plannedTouched = true;
      _saving = t.saving;
      _accountId = t.accountId;
      _toAccountId = t.toAccountId;
      _categoryId = t.categoryId;
      _amount.text = (t.amountCents / 100)
          .toStringAsFixed(2)
          .replaceAll('.', ',');
      _note.text = t.note;
      final auto = Period.forDate(t.date, startDay: widget.startDay);
      if (t.period != auto.key) _manualPeriod = Period.parse(t.period);
    } else {
      _kind = widget.initialKind ?? TxKind.expense;
      // Nuovo movimento: se si guarda un periodo diverso da quello odierno, la data
      // proposta cade dentro quel periodo.
      final today = DateTime.now();
      final cur = Period.forDate(today, startDay: widget.startDay);
      if (widget.initialDate != null) {
        _date = widget.initialDate!;
      } else if (cur == widget.defaultPeriod) {
        _date = today;
      } else {
        _date = widget.defaultPeriod.start(startDay: widget.startDay);
      }
      _planned = _isFuture(_date);
    }
    Future.wait([db.watchAccounts().first, db.defaultAccount()]).then((r) {
      if (!mounted) return;
      final a = r[0] as List<Account>, def = r[1] as String?;
      setState(() {
        _accounts = a;
        // Nuovo movimento: parte dal conto predefinito, se c'è.
        _accountId ??= a.any((x) => x.id == def)
            ? def
            : (a.isEmpty ? null : a.first.id);
      });
    });
    db.watchCategories().first.then((c) {
      if (mounted) setState(() => _categories = c);
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('it', 'IT'),
    );
    if (d != null) {
      setState(() {
        _date = d;
        // Finché non lo scegli tu, un movimento futuro è previsto e uno di oggi o passato no.
        if (!_plannedTouched) _planned = _isFuture(d);
      });
    }
  }

  Future<void> _save() async {
    final cents = parseCents(_amount.text);
    String? error;
    if (cents == null || cents <= 0) {
      error = 'Importo non valido';
    } else if (_accountId == null) {
      error = 'Scegli un conto';
    } else if (_kind == TxKind.transfer &&
        (_toAccountId == null || _toAccountId == _accountId)) {
      error = 'Scegli un conto di destinazione diverso';
    }
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    final isTransfer = _kind == TxKind.transfer;
    await db.upsertTransaction(
      TransactionsCompanion(
        id: Value(widget.existing?.id ?? newId()),
        kind: Value(_kind.name),
        accountId: Value(_accountId!),
        toAccountId: Value(isTransfer ? _toAccountId : null),
        categoryId: Value(isTransfer ? null : _categoryId),
        amountCents: Value(cents!),
        date: Value(_date),
        period: Value(_period.key),
        note: Value(_note.text.trim()),
        updatedAt: Value(AppDatabase.now()),
        planned: Value(_planned),
        saving: Value(isTransfer && _saving),
        deleted: const Value(false),
      ),
    );
    widget.onSaved?.call();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Eliminare il movimento?'),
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
    if (ok == true) {
      await db.deleteTransaction(widget.existing!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTransfer = _kind == TxKind.transfer;
    final cats = _categories.where((c) => c.kind == _kind.name).toList();
    if (_categoryId != null && !cats.any((c) => c.id == _categoryId))
      _categoryId = null;
    final auto = Period.forDate(_date, startDay: widget.startDay);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'Nuovo movimento' : 'Modifica movimento',
        ),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: Icon(ic(Icons.delete_outline)),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          SegmentedButton<TxKind>(
            segments: [
              ButtonSegment(
                value: TxKind.expense,
                label: Text('Uscita'),
                icon: Icon(ic(Icons.north_east)),
              ),
              ButtonSegment(
                value: TxKind.income,
                label: Text('Entrata'),
                icon: Icon(ic(Icons.south_west)),
              ),
              ButtonSegment(
                value: TxKind.transfer,
                label: Text('Giroconto'),
                icon: Icon(ic(Icons.swap_horiz)),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            autofocus: widget.existing == null,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Importo',
              suffixText: '€',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _accountId,
            decoration: InputDecoration(
              labelText: isTransfer ? 'Da conto' : 'Conto',
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final a in _accounts)
                DropdownMenuItem(value: a.id, child: Text(a.name)),
            ],
            onChanged: (v) => setState(() => _accountId = v),
          ),
          if (isTransfer) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _toAccountId,
              decoration: const InputDecoration(
                labelText: 'A conto',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final a in _accounts.where((a) => a.id != _accountId))
                  DropdownMenuItem(value: a.id, child: Text(a.name)),
              ],
              onChanged: (v) => setState(() => _toAccountId = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Messo da parte'),
              subtitle: const Text(
                'Risparmio o investimento: nel report non conta come spesa',
              ),
              value: _saving,
              onChanged: (v) => setState(() => _saving = v),
            ),
          ] else ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Categoria',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Nessuna'),
                ),
                for (final c in cats)
                  DropdownMenuItem<String?>(
                    value: c.id,
                    child: categoryLabel(context, c),
                  ),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
          ],
          const SizedBox(height: 12),
          ListTile(
            shape: RoundedRectangleBorder(
              side: BorderSide(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(4),
            ),
            leading: Icon(ic(Icons.calendar_month)),
            title: Text(DateFormat('EEEE d MMMM y', 'it_IT').format(_date)),
            subtitle: const Text('Data del movimento'),
            onTap: _pickDate,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Previsto (da confermare)'),
            subtitle: const Text(
              'Non conta in entrate, uscite e saldo finché non lo confermi',
            ),
            value: _planned,
            onChanged: (v) => setState(() {
              _planned = v;
              _plannedTouched = true;
            }),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mese di competenza'),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(ic(Icons.chevron_left)),
                        onPressed: () =>
                            setState(() => _manualPeriod = _period.previous),
                      ),
                      Expanded(
                        child: Text(
                          '${monthNames[_period.month - 1]} ${_period.year}',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        icon: Icon(ic(Icons.chevron_right)),
                        onPressed: () =>
                            setState(() => _manualPeriod = _period.next),
                      ),
                    ],
                  ),
                  if (_manualPeriod != null && _manualPeriod != auto)
                    TextButton.icon(
                      icon: Icon(ic(Icons.auto_fix_high)),
                      label: Text(
                        'Ripristina automatico (${monthNames[auto.month - 1]} ${auto.year})',
                      ),
                      onPressed: () => setState(() => _manualPeriod = null),
                    )
                  else
                    Text(
                      'Calcolato dalla data (il periodo inizia il giorno ${widget.startDay})',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: const InputDecoration(
              labelText: 'Nota',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      // Fisso in basso: resta visibile (sopra la tastiera) anche scorrendo il modulo.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _save,
            icon: Icon(ic(Icons.check)),
            label: const Text('Salva'),
          ),
        ),
      ),
    );
  }
}
