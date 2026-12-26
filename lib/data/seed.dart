import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'database.dart';

const _uuid = Uuid();

String newId() => _uuid.v4();

/// Al primo avvio crea due conti e alcune categorie di base.
///
/// Gli id sono fissi e `updatedAt` è 1: se due dispositivi partono entrambi vuoti
/// creano le stesse righe e la sincronizzazione le unisce senza duplicati; ogni
/// modifica dell'utente (più recente) ha la precedenza.
Future<void> seedIfEmpty(AppDatabase db) async {
  final has = await (db.select(db.accounts)..limit(1)).get();
  if (has.isNotEmpty) return;
  const t = 1;

  await db.upsertAccount(AccountsCompanion.insert(id: 'seed-acc-main', name: 'Conto principale', updatedAt: t));
  await db.upsertAccount(AccountsCompanion.insert(
      id: 'seed-acc-cash', name: 'Contanti', sortOrder: const Value(1), updatedAt: t));

  const expense = ['Casa', 'Spesa alimentare', 'Trasporti', 'Svago', 'Salute', 'Bollette', 'Altro'];
  const income = ['Stipendio', 'Altre entrate'];
  for (final n in expense) {
    await db.upsertCategory(CategoriesCompanion.insert(
        id: 'seed-cat-exp-${n.toLowerCase().replaceAll(' ', '-')}', name: n, kind: 'expense', updatedAt: t));
  }
  for (final n in income) {
    await db.upsertCategory(CategoriesCompanion.insert(
        id: 'seed-cat-inc-${n.toLowerCase().replaceAll(' ', '-')}', name: n, kind: 'income', updatedAt: t));
  }
}
