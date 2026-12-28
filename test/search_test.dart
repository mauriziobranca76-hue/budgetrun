import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/data/database.dart';
import 'package:budgetrun/data/search.dart';

Transaction tx(
  String id,
  int cents,
  String note, {
  String kind = 'expense',
  String acc = 'a',
  String? cat,
  DateTime? date,
  bool planned = false,
}) => Transaction(
  id: id,
  kind: kind,
  accountId: acc,
  toAccountId: null,
  categoryId: cat,
  amountCents: cents,
  date: date ?? DateTime(2027, 1, 10),
  period: '2027-01',
  note: note,
  updatedAt: 1,
  deleted: false,
  planned: planned,
  holdPlanned: false,
  saving: false,
);

void main() {
  final all = [
    tx('1', 5000, 'Spesa Coop', cat: 'c1'),
    tx('2', 5400, 'Benzina Eni', cat: 'c2', date: DateTime(2027, 1, 12)),
    tx('3', 9900, 'Cena fuori', cat: 'c1', acc: 'b'),
    tx('4', 5000, 'Previsto', planned: true),
    tx('5', 240000, 'Stipendio', kind: 'income'),
  ];
  final cats = {'c1': 'Cibo', 'c2': 'Auto'};

  test('testo: nota e categoria, tutte le parole', () {
    expect(
      searchTransactions(
        all,
        const SearchFilters(text: 'coop spesa'),
      ).map((t) => t.id),
      ['1'],
    );
    expect(
      searchTransactions(
        all,
        const SearchFilters(text: 'cibo'),
        categoryNames: cats,
      ).map((t) => t.id).toSet(),
      {'1', '3'},
    );
  });

  test('importo indicativo con margine', () {
    // circa 50 € ±10% -> 45..55: trova 50,00 e 54,00, non 99
    final r = searchTransactions(
      all,
      const SearchFilters(amountCents: 5000, tolerance: 0.10),
    );
    expect(r.map((t) => t.id).toSet(), {'1', '2', '4'});
    expect(
      searchTransactions(
        all,
        const SearchFilters(amountCents: 5000, tolerance: 0),
      ).length,
      2,
    );
  });

  test('filtri per conto, tipo, date e previsti', () {
    expect(
      searchTransactions(all, const SearchFilters(accountId: 'b')).single.id,
      '3',
    );
    expect(
      searchTransactions(all, const SearchFilters(kind: 'income')).single.id,
      '5',
    );
    expect(
      searchTransactions(
        all,
        SearchFilters(from: DateTime(2027, 1, 11), to: DateTime(2027, 1, 12)),
      ).single.id,
      '2',
    );
    expect(
      searchTransactions(
        all,
        const SearchFilters(includePlanned: false),
      ).any((t) => t.id == '4'),
      isFalse,
    );
  });

  test('i più recenti per primi', () {
    expect(searchTransactions(all, const SearchFilters()).first.id, '2');
  });
}
