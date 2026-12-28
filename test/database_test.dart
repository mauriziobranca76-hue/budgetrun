import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/core/period.dart';
import 'package:budgetrun/data/database.dart';
import 'package:budgetrun/data/seed.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('seed crea conti e categorie una sola volta', () async {
    await seedIfEmpty(db);
    await seedIfEmpty(db);
    expect((await db.watchAccounts().first).length, 2);
    expect((await db.watchCategories().first).isNotEmpty, isTrue);
  });

  test('giorno di inizio: default 26 e modificabile', () async {
    expect(await db.watchStartDay().first, 26);
    await db.setStartDay(20);
    expect(await db.watchStartDay().first, 20);
  });

  test('movimento del 26 dicembre finisce nel periodo di gennaio', () async {
    await seedIfEmpty(db);
    final acc = (await db.watchAccounts().first).first;
    final date = DateTime(2026, 12, 26);
    await db.upsertTransaction(
      TransactionsCompanion.insert(
        id: newId(),
        kind: 'expense',
        accountId: acc.id,
        amountCents: 1250,
        date: date,
        period: Period.forDate(date, startDay: 26).key,
        updatedAt: AppDatabase.now(),
      ),
    );
    final txs = await db.watchTransactions().first;
    expect(txs.single.period, '2027-01');
  });

  test('cancellazione logica: la riga resta ma non è visibile', () async {
    await seedIfEmpty(db);
    final acc = (await db.watchAccounts().first).first;
    final id = newId();
    await db.upsertTransaction(
      TransactionsCompanion.insert(
        id: id,
        kind: 'income',
        accountId: acc.id,
        amountCents: 100,
        date: DateTime(2027, 1, 1),
        period: '2027-01',
        updatedAt: AppDatabase.now(),
      ),
    );
    await db.deleteTransaction(id);
    expect(await db.watchTransactions().first, isEmpty);
    expect((await db.select(db.transactions).get()).single.deleted, isTrue);
  });
}
