import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/data/csv_import.dart';
import 'package:budgetrun/data/recurring.dart';
import 'package:budgetrun/core/period.dart';

void main() {
  homeMoneyTests();
  test('CSV con punto e virgola, importo con segno e virgolette', () {
    const csv =
        'Data;Descrizione;Importo;Categoria;Conto\n'
        '26/12/2026;"Spesa; Coop";-45,30;Spesa alimentare;Banca\n'
        '25/12/2026;Stipendio;1.800,00;Stipendio;Banca\n'
        'data errata;X;1,00;;\n';
    final r = parseCsv(csv);
    expect(r.rows.length, 2);
    expect(r.skipped, 1);
    expect(r.rows[0].cents, -4530);
    expect(r.rows[0].note, 'Spesa; Coop');
    expect(r.rows[0].date, DateTime(2026, 12, 26));
    expect(r.rows[1].cents, 180000);
    expect(r.rows[1].account, 'Banca');
  });

  test('colonne Entrate/Uscite separate', () {
    const csv =
        'Data,Descrizione,Entrate,Uscite\n2027-01-05,Rimborso,20.50,\n2027-01-06,Bar,,3.20\n';
    final r = parseCsv(csv);
    expect(r.rows.map((e) => e.cents), [2050, -320]);
  });

  test('intestazione non riconosciuta: nessuna riga', () {
    final r = parseCsv('a;b;c\n1;2;3\n');
    expect(r.rows, isEmpty);
  });

  test(
    'id stabili: stesso file -> stessi id, righe identiche distinte da n',
    () {
      final a = ImportRow(
        date: DateTime(2027, 1, 1),
        cents: -100,
        note: 'caffè',
      );
      final b = ImportRow(
        date: DateTime(2027, 1, 1),
        cents: -100,
        note: 'caffè',
      );
      expect(a.stableId(0), b.stableId(0));
      expect(a.stableId(0), isNot(a.stableId(1)));
    },
  );

  test('data dei ricorrenti con inizio periodo 26', () {
    final p = Period.parse('2027-01');
    expect(recurringDate(p, 27, 26), DateTime(2026, 12, 27));
    expect(recurringDate(p, 10, 26), DateTime(2027, 1, 10));
    expect(recurringDate(p, 15, 1), DateTime(2027, 1, 15));
  });
}

void homeMoneyTests() {
  group('formato HomeMoney', () {
    const sample =
        '﻿date;account;category;total;currency;description;transfer\r\n'
        '12/06/2019;Sella;Generico;3712,54;€;Introdotto il resto: 3293.54 €;\r\n'
        '13/06/2019;Fineco;Alloggio\\Bollette;-33,74;€;Telecom;\r\n'
        '10/12/2020;Fineco;;-2000,00;€;risparmi;Sella\r\n'
        '10/12/2020;Sella;;2000,00;€;risparmi;Fineco\r\n'
        '10/12/2020;Fineco;Категория удалена;-5,00;€;Pantaloni;\r\n';

    test('colonne, giroconti, correzioni e categorie', () {
      final r = parseCsv(sample);
      expect(r.rows.length, 5);
      expect(r.rows[0].isBalanceAdjust, isTrue);
      expect(r.rows[1].category, 'Alloggio › Bollette');
      expect(r.rows[1].isBalanceAdjust, isFalse);
      expect(r.rows[2].transferTo, 'Sella');
      expect(r.rows[2].cents, -200000);
      expect(r.rows[3].transferTo, 'Fineco');
      expect(r.rows[4].category, isNull); // categoria eliminata
    });
  });

  test('file reale di HomeMoney (se presente nella cartella)', () {
    final dir = Directory('.');
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.export.csv'))
        .toList();
    if (files.isEmpty) return;
    final r = parseCsv(files.first.readAsStringSync());
    expect(r.rows.length, greaterThan(3000));
    expect(r.rows.where((e) => e.transferTo != null).length, 16);
    // Il saldo di Sella calcolato dal file (fino a oggi) coincide con HomeMoney: 3.215,60 €
    final today = DateTime(2026, 12, 26);
    final sella = r.rows
        .where((e) => e.account == 'Sella' && !e.date.isAfter(today))
        .fold<int>(0, (s, e) => s + e.cents);
    expect(sella, 321560);
  });
}
