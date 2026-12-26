import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/core/period.dart';

void main() {
  test('giorno 25 resta nel mese, giorno 26 passa al successivo', () {
    expect(Period.forDate(DateTime(2026, 12, 25), startDay: 26).key, '2026-12');
    expect(Period.forDate(DateTime(2026, 12, 26), startDay: 26).key, '2027-01');
    expect(Period.forDate(DateTime(2027, 1, 25), startDay: 26).key, '2027-01');
    expect(Period.forDate(DateTime(2027, 1, 26), startDay: 26).key, '2027-02');
  });

  test('startDay 1 = mese di calendario', () {
    expect(Period.forDate(DateTime(2026, 12, 31)).key, '2026-12');
  });

  test('limiti del periodo', () {
    final p = Period.parse('2027-01');
    expect(p.start(startDay: 26), DateTime(2026, 12, 26));
    expect(p.end(startDay: 26), DateTime(2027, 1, 25));
    expect(p.start(), DateTime(2027, 1, 1));
    expect(p.end(), DateTime(2027, 1, 31));
  });

  test('febbraio con giorno di inizio 30', () {
    final p = Period.parse('2027-03');
    expect(p.start(startDay: 30), DateTime(2027, 2, 28));
    expect(p.end(startDay: 30), DateTime(2027, 3, 29));
  });
}
