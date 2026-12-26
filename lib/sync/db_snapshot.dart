import '../data/database.dart';
import 'snapshot.dart';

/// Lettura e scrittura della fotografia dei dati sul database locale.
extension DbSnapshot on AppDatabase {
  Future<Snapshot> exportSnapshot() async => {
        'accounts': [for (final r in await select(accounts).get()) r.toJson()],
        'categories': [for (final r in await select(categories).get()) r.toJson()],
        'transactions': [for (final r in await select(transactions).get()) r.toJson()],
        'budgets': [for (final r in await select(budgets).get()) r.toJson()],
        'recurrings': [for (final r in await select(recurrings).get()) r.toJson()],
        'settings': [for (final r in await select(settings).get()) r.toJson()],
      };

  /// Scrive le righe [rows] nel database, in un'unica transazione.
  Future<void> applySnapshot(Snapshot rows) => transaction(() async {
        for (final r in rows['accounts'] ?? const <Row>[]) {
          await into(accounts).insertOnConflictUpdate(Account.fromJson(r));
        }
        for (final r in rows['categories'] ?? const <Row>[]) {
          await into(categories).insertOnConflictUpdate(Category.fromJson(r));
        }
        for (final r in rows['transactions'] ?? const <Row>[]) {
          await into(transactions).insertOnConflictUpdate(Transaction.fromJson(r));
        }
        for (final r in rows['budgets'] ?? const <Row>[]) {
          await into(budgets).insertOnConflictUpdate(Budget.fromJson(r));
        }
        for (final r in rows['recurrings'] ?? const <Row>[]) {
          await into(recurrings).insertOnConflictUpdate(Recurring.fromJson(r));
        }
        for (final r in rows['settings'] ?? const <Row>[]) {
          await into(settings).insertOnConflictUpdate(Setting.fromJson(r));
        }
      });
}
