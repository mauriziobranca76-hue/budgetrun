import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/data/database.dart';
import 'package:budgetrun/ui/category_icons.dart';

void main() {
  emojiTests();
  test('icona automatica dal nome della categoria', () {
    expect(guessIconKey('Pagamenti › Benzina', 'expense'), 'fuel');
    expect(guessIconKey('Alloggio › Bollette', 'expense'), 'power');
    expect(guessIconKey('Stipendio', 'income'), 'work');
    expect(guessIconKey('Boh', 'expense'), isNull);
    expect(categoryIconChoices.containsKey('fuel'), isTrue);
  });

  test('icona e colore scelti si salvano e si possono togliere', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.upsertCategory(
      CategoriesCompanion.insert(
        id: 'c1',
        name: 'Auto',
        kind: 'expense',
        icon: const Value('car'),
        color: const Value(0xFF2563EB),
        updatedAt: 1,
      ),
    );
    var c = (await db.watchCategories().first).firstWhere((x) => x.id == 'c1');
    expect(c.icon, 'car');
    expect(c.color, 0xFF2563EB);
    await db.upsertCategory(
      CategoriesCompanion.insert(
        id: 'c1',
        name: 'Auto',
        kind: 'expense',
        icon: const Value(null),
        color: const Value(null),
        updatedAt: 2,
      ),
    );
    c = (await db.watchCategories().first).firstWhere((x) => x.id == 'c1');
    expect(c.icon, isNull);
    expect(c.color, isNull);
  });
}

void emojiTests() {
  test('emoji come icona della categoria', () {
    const c = Category(
      id: 'x',
      name: 'Spesa',
      kind: 'expense',
      icon: 'e:🛒',
      color: null,
      updatedAt: 1,
      deleted: false,
    );
    expect(emojiOf(c), '🛒');
    const d = Category(
      id: 'y',
      name: 'Auto',
      kind: 'expense',
      icon: 'car',
      color: null,
      updatedAt: 1,
      deleted: false,
    );
    expect(emojiOf(d), isNull);
    expect(categoryIconData(c), isNotNull);
  });
}
