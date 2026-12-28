import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/sync/codec.dart';
import 'package:budgetrun/sync/snapshot.dart';

void main() {
  final snap = <String, List<Row>>{
    'accounts': [
      {
        'id': 'a',
        'name': 'Banca è à',
        'initialCents': 100,
        'sortOrder': 0,
        'updatedAt': 5,
        'deleted': false,
      },
    ],
    'settings': [
      {'key': 'startDay', 'value': '26', 'updatedAt': 7},
    ],
  };

  test('andata e ritorno compressi, con caratteri accentati', () {
    final bytes = encodeSnapshot(snap);
    expect(bytes[0], 0x1f); // gzip
    final back = decodeSnapshot(bytes);
    expect(back['accounts']!.single['name'], 'Banca è à');
    expect(back['settings']!.single['value'], '26');
    expect(back['transactions'], isEmpty); // tabelle assenti -> vuote
  });

  test('legge anche il JSON non compresso (formato precedente)', () {
    final plain = utf8.encode(jsonEncode({'version': 1, ...snap}));
    expect(decodeSnapshot(plain)['accounts']!.length, 1);
  });

  test('il file compresso è molto più piccolo', () {
    final big = <String, List<Row>>{
      'transactions': [
        for (var i = 0; i < 4000; i++)
          {
            'id': 'imp:$i',
            'kind': 'expense',
            'accountId': 'imp-acc:fineco',
            'amountCents': i,
            'note': 'Spesa $i',
            'updatedAt': 1,
            'deleted': false,
          },
      ],
    };
    final plain = utf8.encode(jsonEncode(big)).length;
    final zipped = encodeSnapshot(big).length;
    expect(zipped, lessThan(plain ~/ 4));
  });
}
