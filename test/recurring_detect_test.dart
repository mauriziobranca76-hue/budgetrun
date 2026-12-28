import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/core/period.dart';
import 'package:budgetrun/data/database.dart';
import 'package:budgetrun/data/recurring.dart';
import 'package:budgetrun/data/recurring_detect.dart';
import 'package:budgetrun/data/seed.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> add(
    String id,
    DateTime d,
    String period,
    int cents,
    String note,
    String acc,
  ) => db.upsertTransaction(
    TransactionsCompanion.insert(
      id: id,
      kind: 'expense',
      accountId: acc,
      amountCents: cents,
      date: d,
      period: period,
      note: Value(note),
      updatedAt: 1,
    ),
  );

  test('trova le spese future ripetute e le converte in ricorrenti', () async {
    await seedIfEmpty(db);
    final acc = (await db.watchAccounts().first).first.id;
    final today = DateTime(2026, 12, 26);
    for (var m = 1; m <= 4; m++) {
      await add(
        'r$m',
        DateTime(2027, m, 5),
        '2027-${m.toString().padLeft(2, '0')}',
        75,
        'spese conto',
        acc,
      );
    }
    await add('x1', DateTime(2027, 1, 10), '2027-01', 6186, 'una tantum', acc);
    await add(
      'p1',
      DateTime(2026, 11, 5),
      '2026-11',
      75,
      'spese conto',
      acc,
    ); // passato: ignorato

    final cands = detectRecurringCandidates(
      await db.watchTransactions().first,
      today,
    );
    expect(cands.length, 1);
    expect(cands.single.txs.length, 4);
    expect(cands.single.day, 5);
    expect(cands.single.fromPeriod, '2027-01');

    await convertToRecurring(db, cands);
    expect((await db.watchRecurrings().first).single.dayOfMonth, 5);
    final left = await db.watchTransactions().first;
    expect(left.map((t) => t.id).toSet(), {
      'x1',
      'p1',
    }); // i futuri singoli sono sostituiti

    // Il ricorrente genera il movimento del periodo corrente, con data corretta.
    await generateRecurrings(db, now: DateTime(2027, 1, 3), monthsAhead: 0);
    final gen = (await db.watchTransactions().first)
        .where((t) => t.id.startsWith('rec:'))
        .single;
    expect(gen.date, DateTime(2027, 1, 5));
    expect(gen.period, '2027-01');
    expect(gen.planned, isTrue); // il 3 gennaio il 5 è ancora futuro: previsto

    // Arrivato il 5, il ricorrente si conferma da solo; un movimento a mano resta previsto.
    await add('manual', DateTime(2027, 1, 20), '2027-01', 900, 'a mano', acc);
    await (db.update(db.transactions)..where((t) => t.id.equals('manual')))
        .write(const TransactionsCompanion(planned: Value(true)));
    await generateRecurrings(db, now: DateTime(2027, 1, 5), monthsAhead: 0);
    final after = await db.watchTransactions().first;
    expect(after.firstWhere((t) => t.id.startsWith('rec:')).planned, isFalse);
    expect(after.firstWhere((t) => t.id == 'manual').planned, isTrue);

    // Annullata la conferma, il ricorrente resta previsto anche dopo i controlli successivi.
    final recId = after.firstWhere((t) => t.id.startsWith('rec:')).id;
    await db.unconfirmTransaction(recId);
    await generateRecurrings(db, now: DateTime(2027, 1, 6), monthsAhead: 0);
    expect(
      (await db.watchTransactions().first)
          .firstWhere((t) => t.id == recId)
          .planned,
      isTrue,
    );
    await db.confirmTransaction(recId);
    expect(
      (await db.watchTransactions().first)
          .firstWhere((t) => t.id == recId)
          .planned,
      isFalse,
    );
  });

  test('genera anche i mesi futuri come previsti e li toglie se il ricorrente è eliminato', () async {
    await seedIfEmpty(db);
    final acc = (await db.watchAccounts().first).first.id;
    await db.upsertRecurring(
      RecurringsCompanion.insert(
        id: 'r1',
        kind: 'expense',
        accountId: acc,
        amountCents: 500,
        dayOfMonth: 10,
        fromPeriod: '2027-01',
        updatedAt: 1,
      ),
    );
    await generateRecurrings(db, now: DateTime(2027, 1, 3), monthsAhead: 3);
    var rec = (await db.watchTransactions().first)
        .where((t) => t.id.startsWith('rec:'))
        .toList();
    expect(rec.map((t) => t.period).toSet(), {
      '2027-01',
      '2027-02',
      '2027-03',
      '2027-04',
    });
    expect(rec.every((t) => t.planned), isTrue);

    await db.deleteRecurring('r1');
    await generateRecurrings(db, now: DateTime(2027, 1, 3), monthsAhead: 3);
    rec = (await db.watchTransactions().first)
        .where((t) => t.id.startsWith('rec:'))
        .toList();
    expect(rec, isEmpty);
  });

  test(
    'le spese di domenica slittano al lunedì solo per quel mese; le entrate no',
    () async {
      await seedIfEmpty(db);
      final acc = (await db.watchAccounts().first).first.id;
      // Il 10 gennaio 2027 è domenica, il 10 febbraio e il 10 marzo no.
      await db.upsertRecurring(
        RecurringsCompanion.insert(
          id: 'spesa',
          kind: 'expense',
          accountId: acc,
          amountCents: 500,
          dayOfMonth: 10,
          fromPeriod: '2027-01',
          updatedAt: 1,
        ),
      );
      await db.upsertRecurring(
        RecurringsCompanion.insert(
          id: 'stip',
          kind: 'income',
          accountId: acc,
          amountCents: 900,
          dayOfMonth: 10,
          fromPeriod: '2027-01',
          updatedAt: 1,
        ),
      );
      await generateRecurrings(db, now: DateTime(2027, 1, 3), monthsAhead: 2);
      final all = await db.watchTransactions().first;
      DateTime d(String id) => all.firstWhere((t) => t.id == id).date;
      expect(d('rec:spesa:2027-01'), DateTime(2027, 1, 11)); // slitta al lunedì
      expect(
        d('rec:spesa:2027-02'),
        DateTime(2027, 2, 10),
      ); // torna al giorno impostato
      expect(d('rec:spesa:2027-03'), DateTime(2027, 3, 10));
      expect(
        d('rec:stip:2027-01'),
        DateTime(2027, 1, 10),
      ); // le entrate restano
      expect(skipSunday(DateTime(2027, 2, 28)), DateTime(2027, 3, 1));
    },
  );

  test('giorno 31 in un mese corto cade sull\'ultimo giorno', () {
    expect(
      recurringDate(Period.parse('2027-03'), 31, 26),
      DateTime(2027, 2, 28),
    );
  });

  test('modificando un ricorrente, i movimenti futuri previsti prendono la nuova categoria', () async {
    await seedIfEmpty(db);
    final acc = (await db.watchAccounts().first).first.id;
    final cats = await db.watchCategories().first;
    final vecchia = cats.first.id, nuova = cats.last.id;
    await db.upsertRecurring(
      RecurringsCompanion.insert(
        id: 'rv',
        kind: 'expense',
        accountId: acc,
        amountCents: 500,
        dayOfMonth: 12,
        fromPeriod: '2027-01',
        categoryId: Value(vecchia),
        updatedAt: 1,
      ),
    );
    await generateRecurrings(db, now: DateTime(2027, 1, 3), monthsAhead: 2);
    await db.confirmTransaction(
      'rec:rv:2027-01',
    ); // già avvenuto: fa parte del passato
    await (db.update(db.recurrings)..where((r) => r.id.equals('rv'))).write(
      RecurringsCompanion(
        categoryId: Value(nuova),
        amountCents: const Value(700),
        updatedAt: Value(AppDatabase.now()),
      ),
    );
    await refreshRecurringInstances(db, 'rv');
    final rows = (await db.watchTransactions().first)
        .where((t) => t.id.startsWith('rec:rv:'))
        .toList();
    expect(rows, isNotEmpty);
    final passato = rows.firstWhere((t) => t.id == 'rec:rv:2027-01');
    expect(passato.categoryId, vecchia); // il confermato non cambia
    expect(passato.amountCents, 500);
    final futuri = rows.where((t) => t.id != 'rec:rv:2027-01');
    expect(
      futuri.every((t) => t.categoryId == nuova && t.amountCents == 700),
      isTrue,
    );
  });
}
