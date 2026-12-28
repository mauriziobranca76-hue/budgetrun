import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/data/database.dart';
import 'package:budgetrun/sync/db_snapshot.dart';
import 'package:budgetrun/sync/snapshot.dart';

void main() {
  test('icone/emoji/colori delle categorie e impostazioni viaggiano da un dispositivo all\'altro', () async {
    final pc = AppDatabase.forTesting(NativeDatabase.memory());
    final phone = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(pc.close);
    addTearDown(phone.close);

    // Sul PC: una categoria con emoji e colore, e le scelte di aspetto.
    await pc.upsertCategory(
      CategoriesCompanion.insert(
        id: 'c1',
        name: 'Spesa',
        kind: 'expense',
        icon: const Value('e:🛒'),
        color: const Value(0xFF16A34A),
        updatedAt: 50,
      ),
    );
    await pc.setSetting('uiIcons', 'bold');
    await pc.setSetting('themePalette', 'violet');

    // Il telefono ha la stessa categoria, più vecchia e senza icona.
    await phone.upsertCategory(
      CategoriesCompanion.insert(
        id: 'c1',
        name: 'Spesa',
        kind: 'expense',
        updatedAt: 1,
      ),
    );

    final merged = mergeSnapshots(
      await phone.exportSnapshot(),
      await pc.exportSnapshot(),
    );
    await phone.applySnapshot(merged.toApplyLocal);

    final c = (await phone.watchCategories().first).firstWhere(
      (x) => x.id == 'c1',
    );
    expect(c.icon, 'e:🛒');
    expect(c.color, 0xFF16A34A);
    expect(await phone.watchSetting('uiIcons').first, 'bold');
    expect(await phone.watchSetting('themePalette').first, 'violet');
  });

  test('stesso orario ma una copia senza icona: vince quella con l\'icona e viene ricaricata', () {
    Row cat(String? icon) => {
      'id': 'c1',
      'name': 'Sky',
      'kind': 'expense',
      'parentId': null,
      'updatedAt': 100,
      'deleted': false,
      'icon': icon,
      'color': null,
    };
    // PC ha l'emoji, Drive la copia senza.
    var r = mergeSnapshots(
      {
        'categories': [cat('e:📺')],
      },
      {
        'categories': [cat(null)],
      },
    );
    expect(r.merged['categories']!.single['icon'], 'e:📺');
    expect(r.needUpload, isTrue);
    // Telefono senza icona, Drive con l'emoji.
    r = mergeSnapshots(
      {
        'categories': [cat(null)],
      },
      {
        'categories': [cat('e:📺')],
      },
    );
    expect(r.toApplyLocal['categories']!.single['icon'], 'e:📺');
    // Copie uguali: niente da fare.
    r = mergeSnapshots(
      {
        'categories': [cat('e:📺')],
      },
      {
        'categories': [cat('e:📺')],
      },
    );
    expect(r.needUpload, isFalse);
    expect(r.changedLocal, isFalse);
  });
}
