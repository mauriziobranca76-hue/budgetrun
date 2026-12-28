import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;

import 'database.dart';

/// Gruppo di movimenti futuri uguali che si ripetono ogni mese: candidato a diventare ricorrente.
class RecurringCandidate {
  RecurringCandidate(this.key, this.txs);

  final String key;
  final List<Transaction> txs; // ordinati per data

  Transaction get first => txs.first;
  int get day => first.date.day;
  String get fromPeriod =>
      txs.map((t) => t.period).reduce((a, b) => a.compareTo(b) <= 0 ? a : b);

  /// Id deterministico: la conversione fatta su due dispositivi non crea doppioni.
  String get recurringId =>
      'conv:${sha1.convert(utf8.encode(key)).toString().substring(0, 16)}';
}

/// Raggruppa i movimenti dopo [today] con stessi tipo, conti, categoria, importo e nota,
/// presenti in almeno [minCount] periodi diversi.
List<RecurringCandidate> detectRecurringCandidates(
  Iterable<Transaction> all,
  DateTime today, {
  int minCount = 3,
}) {
  final limit = DateTime(today.year, today.month, today.day, 23, 59, 59);
  final groups = <String, List<Transaction>>{};
  for (final t in all) {
    if (t.deleted || !t.date.isAfter(limit) || t.id.startsWith('rec:'))
      continue;
    final key = [
      t.kind,
      t.accountId,
      t.toAccountId ?? '',
      t.categoryId ?? '',
      t.amountCents,
      t.note.trim().toLowerCase(),
    ].join('|');
    groups.putIfAbsent(key, () => []).add(t);
  }
  final out = <RecurringCandidate>[];
  groups.forEach((key, list) {
    if (list.map((t) => t.period).toSet().length < minCount) return;
    list.sort((a, b) => a.date.compareTo(b.date));
    out.add(RecurringCandidate(key, list));
  });
  out.sort((a, b) => a.day.compareTo(b.day));
  return out;
}

/// Trasforma i candidati in ricorrenti ed elimina i singoli movimenti futuri che li compongono
/// (i movimenti dei mesi si rigenerano da soli, uno per periodo).
Future<void> convertToRecurring(
  AppDatabase db,
  Iterable<RecurringCandidate> cands,
) async {
  for (final c in cands) {
    final t = c.first;
    await db.upsertRecurring(
      RecurringsCompanion.insert(
        id: c.recurringId,
        kind: t.kind,
        accountId: t.accountId,
        toAccountId: Value(t.toAccountId),
        categoryId: Value(t.categoryId),
        amountCents: t.amountCents,
        dayOfMonth: c.day,
        note: Value(t.note.trim()),
        fromPeriod: c.fromPeriod,
        updatedAt: AppDatabase.now(),
      ),
    );
    for (final x in c.txs) {
      await db.deleteTransaction(x.id);
    }
  }
}
