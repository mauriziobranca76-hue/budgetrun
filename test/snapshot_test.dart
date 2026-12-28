import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/sync/snapshot.dart';

Row acc(String id, String name, int t, {bool deleted = false}) => {
  'id': id,
  'name': name,
  'initialCents': 0,
  'sortOrder': 0,
  'updatedAt': t,
  'deleted': deleted,
};

Snapshot snap(List<Row> accounts) => {'accounts': accounts};

void main() {
  test('primo upload: nessun file remoto', () {
    final r = mergeSnapshots(snap([acc('a', 'Banca', 1)]), null);
    expect(r.needUpload, isTrue);
    expect(r.changedLocal, isFalse);
    expect(r.merged['accounts']!.length, 1);
  });

  test('righe nuove da remoto vengono applicate in locale', () {
    final r = mergeSnapshots(
      snap([acc('a', 'Banca', 1)]),
      snap([acc('a', 'Banca', 1), acc('b', 'Cash', 2)]),
    );
    expect(r.toApplyLocal['accounts']!.map((e) => e['id']), ['b']);
    expect(r.needUpload, isFalse);
  });

  test('vince la modifica più recente, in entrambe le direzioni', () {
    final r = mergeSnapshots(
      snap([acc('a', 'Locale nuovo', 10), acc('b', 'Locale vecchio', 1)]),
      snap([acc('a', 'Remoto vecchio', 5), acc('b', 'Remoto nuovo', 7)]),
    );
    final byId = {for (final x in r.merged['accounts']!) x['id']: x['name']};
    expect(byId['a'], 'Locale nuovo');
    expect(byId['b'], 'Remoto nuovo');
    expect(r.needUpload, isTrue); // 'a' locale è più recente
    expect(r.toApplyLocal['accounts']!.single['id'], 'b');
  });

  test('la cancellazione più recente si propaga', () {
    final r = mergeSnapshots(
      snap([acc('a', 'Banca', 1)]),
      snap([acc('a', 'Banca', 9, deleted: true)]),
    );
    expect(r.toApplyLocal['accounts']!.single['deleted'], isTrue);
  });

  test('a parità di data resta il locale e non serve nulla', () {
    final r = mergeSnapshots(
      snap([acc('a', 'X', 3)]),
      snap([acc('a', 'Y', 3)]),
    );
    expect(r.merged['accounts']!.single['name'], 'X');
    expect(r.needUpload, isFalse);
    expect(r.changedLocal, isFalse);
  });

  test('le impostazioni si uniscono per chiave', () {
    final r = mergeSnapshots(
      {
        'settings': [
          {'key': 'startDay', 'value': '26', 'updatedAt': 1},
        ],
      },
      {
        'settings': [
          {'key': 'startDay', 'value': '25', 'updatedAt': 2},
        ],
      },
    );
    expect(r.toApplyLocal['settings']!.single['value'], '25');
  });
}
