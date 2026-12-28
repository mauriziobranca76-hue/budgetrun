import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

// Ogni riga ha un id UUID, `updatedAt` (millisecondi UTC) e `deleted` (cancellazione
// logica): servono alla sincronizzazione, che unisce le righe di più dispositivi
// tenendo la modifica più recente.

class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get initialCents => integer().withDefault(const Constant(0))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Se false, il conto non compare nel report (es. un conto usato solo per i risparmi).
  BoolColumn get inReport => boolean().withDefault(const Constant(true))();
  IntColumn get updatedAt => integer()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// 'income' | 'expense'
  TextColumn get kind => text()();
  TextColumn get parentId => text().nullable()();
  IntColumn get updatedAt => integer()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  /// Icona scelta (chiave di `categoryIconChoices`) e colore ARGB; null = automatici.
  TextColumn get icon => text().nullable()();
  IntColumn get color => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Transactions extends Table {
  TextColumn get id => text()();

  /// 'income' | 'expense' | 'transfer'
  TextColumn get kind => text()();
  TextColumn get accountId => text()();
  TextColumn get toAccountId => text().nullable()();
  TextColumn get categoryId => text().nullable()();

  /// Importo positivo in centesimi.
  IntColumn get amountCents => integer()();

  /// Data reale del movimento.
  DateTimeColumn get date => dateTime()();

  /// Mese di competenza ("2027-01"): calcolato dal giorno di inizio periodo,
  /// ma modificabile a mano per ogni movimento.
  TextColumn get period => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get updatedAt => integer()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  /// Movimento previsto: segnato a calendario ma non ancora avvenuto. Non conta in
  /// entrate, uscite e saldo finché non viene confermato.
  BoolColumn get planned => boolean().withDefault(const Constant(false))();

  /// Se true, la conferma automatica dei ricorrenti lo salta (l'hai riportato a previsto tu).
  BoolColumn get holdPlanned => boolean().withDefault(const Constant(false))();

  /// Giroconto "messo da parte" (risparmio/investimento): nel report non conta come spesa.
  BoolColumn get saving => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Budget mensile per categoria.
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text()();
  IntColumn get amountCents => integer()();
  IntColumn get updatedAt => integer()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Movimento ricorrente mensile: genera un movimento per ogni periodo, con id
/// deterministico (`rec:<id>:<periodo>`) così più dispositivi non lo duplicano.
class Recurrings extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get accountId => text()();
  TextColumn get toAccountId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  IntColumn get amountCents => integer()();

  /// Giorno del mese (1-28) in cui cade il movimento.
  IntColumn get dayOfMonth => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Giroconto "messo da parte" (copiato sui movimenti generati).
  BoolColumn get saving => boolean().withDefault(const Constant(false))();

  /// Primo periodo ("2027-01") da cui generare.
  TextColumn get fromPeriod => text()();
  IntColumn get updatedAt => integer()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Impostazioni sincronizzate (es. `startDay`).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [Accounts, Categories, Transactions, Budgets, Recurrings, Settings],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_open());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(recurrings);
      if (from == 3) await m.addColumn(transactions, transactions.holdPlanned);
      if (from < 5) {
        await m.addColumn(categories, categories.icon);
        await m.addColumn(categories, categories.color);
      }
      if (from < 7) await m.addColumn(accounts, accounts.inReport);
      if (from < 6) {
        await m.addColumn(transactions, transactions.saving);
        // Prima della v2 la tabella dei ricorrenti non esisteva: viene creata già completa.
        if (from >= 2) await m.addColumn(recurrings, recurrings.saving);
      }
      if (from < 3) {
        await m.addColumn(transactions, transactions.planned);
        // I movimenti già segnati nel futuro diventano "previsti".
        await m.addColumn(transactions, transactions.holdPlanned);
        await (update(
          transactions,
        )..where((t) => t.date.isBiggerThanValue(DateTime.now()))).write(
          TransactionsCompanion(
            planned: const Value(true),
            updatedAt: Value(now()),
          ),
        );
      }
    },
  );

  static int now() => DateTime.now().toUtc().millisecondsSinceEpoch;

  // ---- impostazioni

  static const defaultStartDay = 26;

  Stream<int> watchStartDay() =>
      (select(settings)..where((s) => s.key.equals('startDay')))
          .watchSingleOrNull()
          .map((r) => int.tryParse(r?.value ?? '') ?? defaultStartDay);

  Future<void> setStartDay(int day) => into(settings).insertOnConflictUpdate(
    SettingsCompanion.insert(key: 'startDay', value: '$day', updatedAt: now()),
  );

  /// Impostazione generica (testo) per chiave; null se non esiste.
  Stream<String?> watchSetting(String key) => (select(
    settings,
  )..where((s) => s.key.equals(key))).watchSingleOrNull().map((r) => r?.value);

  Future<void> setSetting(String key, String value) => into(settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: value, updatedAt: now()),
      );

  /// Conto mostrato all'apertura dell'app e proposto nei nuovi movimenti (null = tutti).
  Stream<String?> watchDefaultAccount() =>
      (select(settings)..where((s) => s.key.equals('defaultAccount')))
          .watchSingleOrNull()
          .map((r) => (r?.value ?? '').isEmpty ? null : r!.value);

  Future<String?> defaultAccount() => watchDefaultAccount().first;

  Future<void> setDefaultAccount(String? id) => into(settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(
          key: 'defaultAccount',
          value: id ?? '',
          updatedAt: now(),
        ),
      );

  // ---- conti

  Stream<List<Account>> watchAccounts() =>
      (select(accounts)
            ..where((a) => a.deleted.equals(false))
            ..orderBy([
              (a) => OrderingTerm.asc(a.sortOrder),
              (a) => OrderingTerm.asc(a.name),
            ]))
          .watch();

  Future<void> upsertAccount(AccountsCompanion a) =>
      into(accounts).insertOnConflictUpdate(a);

  Future<void> deleteAccount(String id) =>
      (update(accounts)..where((a) => a.id.equals(id))).write(
        AccountsCompanion(deleted: const Value(true), updatedAt: Value(now())),
      );

  // ---- categorie

  Stream<List<Category>> watchCategories() =>
      (select(categories)
            ..where((c) => c.deleted.equals(false))
            ..orderBy([(c) => OrderingTerm.asc(c.name)]))
          .watch();

  Future<void> upsertCategory(CategoriesCompanion c) =>
      into(categories).insertOnConflictUpdate(c);

  /// Una tantum: rimette "adesso" come orario delle categorie con icona o colore, così la versione con
  /// le icone vince su un'eventuale copia senza icona arrivata da Drive con lo stesso orario.
  Future<void> touchStyledCategories() async {
    if ((await watchSetting('iconsTouch').first) == 'done') return;
    final rows =
        await (select(categories)..where(
              (c) =>
                  c.deleted.equals(false) &
                  (c.icon.isNotNull() | c.color.isNotNull()),
            ))
            .get();
    for (final c in rows) {
      await (update(categories)..where((x) => x.id.equals(c.id))).write(
        CategoriesCompanion(updatedAt: Value(now())),
      );
    }
    await setSetting('iconsTouch', 'done');
  }

  Future<void> deleteCategory(String id) =>
      (update(categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(
          deleted: const Value(true),
          updatedAt: Value(now()),
        ),
      );

  // ---- movimenti

  Stream<List<Transaction>> watchTransactions() =>
      (select(transactions)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([
              (t) => OrderingTerm.desc(t.date),
              (t) => OrderingTerm.desc(t.updatedAt),
            ]))
          .watch();

  Future<void> upsertTransaction(TransactionsCompanion t) =>
      into(transactions).insertOnConflictUpdate(t);

  /// Conferma un movimento previsto: da ora conta in entrate, uscite e saldo.
  Future<void> confirmTransaction(String id) =>
      (update(transactions)..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(
          planned: const Value(false),
          holdPlanned: const Value(false),
          updatedAt: Value(now()),
        ),
      );

  /// Annulla una conferma: torna previsto e non viene riconfermato in automatico.
  Future<void> unconfirmTransaction(String id) =>
      (update(transactions)..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(
          planned: const Value(true),
          holdPlanned: const Value(true),
          updatedAt: Value(now()),
        ),
      );

  Future<void> deleteTransaction(String id) =>
      (update(transactions)..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(
          deleted: const Value(true),
          updatedAt: Value(now()),
        ),
      );

  // ---- ricorrenti

  Stream<List<Recurring>> watchRecurrings() =>
      (select(recurrings)..where((r) => r.deleted.equals(false))).watch();

  Future<void> upsertRecurring(RecurringsCompanion r) =>
      into(recurrings).insertOnConflictUpdate(r);

  Future<void> deleteRecurring(String id) =>
      (update(recurrings)..where((r) => r.id.equals(id))).write(
        RecurringsCompanion(
          deleted: const Value(true),
          updatedAt: Value(now()),
        ),
      );

  // ---- budget

  Stream<List<Budget>> watchBudgets() =>
      (select(budgets)..where((b) => b.deleted.equals(false))).watch();

  Future<void> upsertBudget(BudgetsCompanion b) =>
      into(budgets).insertOnConflictUpdate(b);

  /// Si attiva a ogni modifica locale o remota dei dati.
  Stream<void> get anyChange =>
      tableUpdates(TableUpdateQuery.onAllTables(allTables));
}

LazyDatabase _open() => LazyDatabase(() async {
  final dir = await getApplicationSupportDirectory();
  return NativeDatabase.createInBackground(
    File(p.join(dir.path, 'budgetrun.sqlite')),
  );
});
