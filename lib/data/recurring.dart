import 'package:drift/drift.dart';

import '../core/period.dart';
import 'database.dart';

/// Data del movimento ricorrente [day] per il periodo [p].
/// Con giorno di inizio 26, il giorno 27 del periodo "2027-01" è il 27/12/2026.
DateTime recurringDate(Period p, int day, int startDay) {
  final base = (startDay > 1 && day >= startDay) ? p.previous : p;
  final last = DateTime(
    base.year,
    base.month + 1,
    0,
  ).day; // es. 31 in febbraio -> 28
  return DateTime(base.year, base.month, day > last ? last : day);
}

/// Le spese che cadono di domenica slittano al lunedì.
DateTime skipSunday(DateTime d) =>
    d.weekday == DateTime.sunday ? DateTime(d.year, d.month, d.day + 1) : d;

/// Allinea al ricorrente [recId] i suoi movimenti futuri ancora previsti (categoria, conto, importo, nota, data).
/// Si usa quando il ricorrente viene modificato: quelli già confermati restano come sono.
Future<void> refreshRecurringInstances(AppDatabase db, String recId) async {
  final r =
      await (db.select(db.recurrings)
            ..where((x) => x.id.equals(recId) & x.deleted.equals(false)))
          .getSingleOrNull();
  if (r == null) return;
  final startDay = await db.watchStartDay().first;
  final rows =
      await (db.select(db.transactions)..where(
            (t) =>
                t.planned.equals(true) &
                t.deleted.equals(false) &
                t.id.like('rec:$recId:%'),
          ))
          .get();
  for (final t in rows) {
    final p = Period.parse(t.id.substring(t.id.lastIndexOf(':') + 1));
    var date = recurringDate(p, r.dayOfMonth, startDay);
    if (r.kind == 'expense') date = skipSunday(date);
    await (db.update(db.transactions)..where((x) => x.id.equals(t.id))).write(
      TransactionsCompanion(
        kind: Value(r.kind),
        accountId: Value(r.accountId),
        toAccountId: Value(r.toAccountId),
        categoryId: Value(r.categoryId),
        amountCents: Value(r.amountCents),
        note: Value(r.note),
        saving: Value(r.saving),
        date: Value(date),
        period: Value(Period.forDate(date, startDay: startDay).key),
        updatedAt: Value(AppDatabase.now()),
      ),
    );
  }
}

/// Una tantum: allinea tutti i ricorrenti ai loro movimenti futuri (rimedia a modifiche fatte prima di questa regola).
Future<void> refreshAllRecurringInstances(AppDatabase db) async {
  if ((await db.watchSetting('recRefresh').first) == 'done') return;
  final recs = await (db.select(
    db.recurrings,
  )..where((r) => r.deleted.equals(false))).get();
  for (final r in recs) {
    await refreshRecurringInstances(db, r.id);
  }
  await db.setSetting('recRefresh', 'done');
}

/// Crea i movimenti ricorrenti mancanti, dal periodo iniziale fino a [monthsAhead] mesi dopo quello corrente.
///
/// L'id è deterministico (`rec:<id>:<periodo>`): se due dispositivi generano lo
/// stesso movimento, la sincronizzazione li unisce invece di duplicarli. Un movimento
/// già generato e poi eliminato non viene ricreato.
Future<int> generateRecurrings(
  AppDatabase db, {
  DateTime? now,
  int monthsAhead = 12,
}) async {
  final startDay = await db.watchStartDay().first;
  var last = Period.forDate(now ?? DateTime.now(), startDay: startDay);
  // Anche i mesi futuri, come previsti: così si vedono in lista e a calendario in anticipo.
  for (var i = 0; i < monthsAhead; i++) {
    last = last.next;
  }
  final recs = await (db.select(
    db.recurrings,
  )..where((r) => r.deleted.equals(false))).get();
  var created = 0;
  final n = now ?? DateTime.now();
  final endOfToday = DateTime(n.year, n.month, n.day, 23, 59, 59);

  for (final r in recs) {
    var p = Period.parse(r.fromPeriod);
    for (
      var guard = 0;
      guard < 60 && p.key.compareTo(last.key) <= 0;
      guard++, p = p.next
    ) {
      final id = 'rec:${r.id}:${p.key}';
      final exists = await (db.select(
        db.transactions,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (exists != null) continue;
      var date = recurringDate(p, r.dayOfMonth, startDay);
      if (r.kind == 'expense') date = skipSunday(date);
      await db.upsertTransaction(
        TransactionsCompanion.insert(
          id: id,
          kind: r.kind,
          accountId: r.accountId,
          toAccountId: Value(r.toAccountId),
          categoryId: Value(r.categoryId),
          amountCents: r.amountCents,
          date: date,
          // Se lo slittamento porta nel periodo successivo (domenica a fine periodo), segue la data.
          period: Period.forDate(date, startDay: startDay).key,
          note: Value(r.note),
          saving: Value(r.saving),
          // Previsto finché la data non arriva; poi lo confermiamo noi (vedi sotto).
          planned: Value(date.isAfter(endOfToday)),
          updatedAt: AppDatabase.now(),
        ),
      );
      created++;
    }
  }
  // Una tantum: le spese ricorrenti già create, ancora previste, che cadono di domenica slittano al lunedì.
  if ((await db.watchSetting('sundayShift').first) != 'done') {
    final planned =
        await (db.select(db.transactions)..where(
              (t) =>
                  t.planned.equals(true) &
                  t.deleted.equals(false) &
                  t.kind.equals('expense') &
                  t.id.like('rec:%'),
            ))
            .get();
    for (final t in planned) {
      if (t.date.weekday != DateTime.sunday) continue;
      final d = skipSunday(t.date);
      await (db.update(db.transactions)..where((x) => x.id.equals(t.id))).write(
        TransactionsCompanion(
          date: Value(d),
          period: Value(Period.forDate(d, startDay: startDay).key),
          updatedAt: Value(AppDatabase.now()),
        ),
      );
    }
    await db.setSetting('sundayShift', 'done');
  }

  // Un ricorrente eliminato porta via anche i suoi movimenti futuri ancora previsti.
  final liveIds = recs.map((r) => r.id).toSet();
  final orphans =
      await (db.select(db.transactions)..where(
            (t) =>
                t.planned.equals(true) &
                t.deleted.equals(false) &
                t.id.like('rec:%'),
          ))
          .get();
  for (final t in orphans) {
    final recId = t.id.substring(4, t.id.lastIndexOf(':'));
    if (!liveIds.contains(recId)) await db.deleteTransaction(t.id);
  }

  // Arrivata la data, i ricorrenti ancora previsti diventano confermati da soli.
  // (I movimenti aggiunti a mano restano da confermare: qui si toccano solo quelli `rec:`.)
  final due =
      await (db.select(db.transactions)..where(
            (t) =>
                t.planned.equals(true) &
                t.holdPlanned.equals(false) &
                t.deleted.equals(false) &
                t.id.like('rec:%') &
                t.date.isSmallerOrEqualValue(endOfToday),
          ))
          .get();
  for (final t in due) {
    await db.confirmTransaction(t.id);
  }
  return created;
}
