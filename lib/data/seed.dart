import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../ui/category_icons.dart';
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

  await db.upsertAccount(
    AccountsCompanion.insert(
      id: 'seed-acc-main',
      name: 'Conto principale',
      updatedAt: t,
    ),
  );
  await db.upsertAccount(
    AccountsCompanion.insert(
      id: 'seed-acc-cash',
      name: 'Contanti',
      sortOrder: const Value(1),
      updatedAt: t,
    ),
  );

  const expense = [
    'Casa',
    'Spesa alimentare',
    'Trasporti',
    'Svago',
    'Salute',
    'Bollette',
    'Altro',
  ];
  const income = ['Stipendio', 'Altre entrate'];
  // Colori fissi e tutti diversi: uguali su ogni dispositivo, così la sincronizzazione non crea conflitti.
  const palette = [
    0xFF0F766E,
    0xFF2563EB,
    0xFFEA580C,
    0xFF9333EA,
    0xFFDC2626,
    0xFFCA8A04,
    0xFF64748B,
    0xFF16A34A,
    0xFFDB2777,
  ];
  var i = 0;
  for (final n in expense) {
    await db.upsertCategory(
      CategoriesCompanion.insert(
        id: 'seed-cat-exp-${n.toLowerCase().replaceAll(' ', '-')}',
        name: n,
        kind: 'expense',
        color: Value(palette[i++]),
        updatedAt: t,
      ),
    );
  }
  for (final n in income) {
    await db.upsertCategory(
      CategoriesCompanion.insert(
        id: 'seed-cat-inc-${n.toLowerCase().replaceAll(' ', '-')}',
        name: n,
        kind: 'income',
        color: Value(palette[i++]),
        updatedAt: t,
      ),
    );
  }
}

/// Una tantum: salva un colore diverso su ogni categoria che non ne ha uno.
/// Ordine fisso (tipo, nome) così due dispositivi arrivano allo stesso risultato.
Future<void> assignMissingCategoryColors(AppDatabase db) async {
  if ((await db.watchSetting('catColors').first) == 'done') return;
  final cats = await (db.select(
    db.categories,
  )..where((c) => c.deleted.equals(false))).get();
  final used = <int?>[for (final c in cats) c.color];
  final missing = cats.where((c) => c.color == null).toList()
    ..sort((a, b) {
      final k = a.kind.compareTo(b.kind);
      return k != 0 ? k : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  for (final c in missing) {
    final color = freeCategoryColor(used);
    used.add(color);
    await (db.update(db.categories)..where((x) => x.id.equals(c.id))).write(
      CategoriesCompanion(
        color: Value(color),
        updatedAt: Value(AppDatabase.now()),
      ),
    );
  }
  await db.setSetting('catColors', 'done');
}
