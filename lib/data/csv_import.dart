import 'package:crypto/crypto.dart';

import 'dart:convert';

import '../core/money.dart';

/// Riga letta da un file CSV, pronta per l'importazione.
class ImportRow {
  ImportRow({
    required this.date,
    required this.cents,
    this.note = '',
    this.category,
    this.account,
    this.transferTo,
    this.isBalanceAdjust = false,
  });

  final DateTime date;

  /// Con segno: negativo = uscita, positivo = entrata.
  final int cents;
  final String note;
  final String? category;
  final String? account;

  /// Conto di destinazione se la riga è metà di un giroconto (l'altra metà ha segno opposto).
  final String? transferTo;

  /// Riga di sola correzione del saldo (es. "Introdotto il resto" di HomeMoney): non è una spesa né un'entrata.
  final bool isBalanceAdjust;

  /// Id stabile: importare due volte lo stesso file non crea duplicati.
  /// [n] distingue righe identiche nello stesso file (es. due caffè uguali lo stesso giorno).
  String stableId(int n) {
    final raw =
        '${date.toIso8601String()}|$cents|$note|${category ?? ''}|${account ?? ''}|${transferTo ?? ''}|$n';
    return 'imp:${sha1.convert(utf8.encode(raw))}';
  }
}

class CsvParseResult {
  CsvParseResult(this.rows, this.skipped, this.columns);
  final List<ImportRow> rows;
  final int skipped;

  /// Colonne riconosciute (per mostrarle all'utente).
  final Map<String, String> columns;
}

/// Legge un CSV (separatore `;`, `,` o tab, rilevato dall'intestazione).
/// Riconosce le colonne per nome: data, importo (oppure entrate/uscite), descrizione/note,
/// categoria, conto.
CsvParseResult parseCsv(String text) {
  final lines = _records(text);
  if (lines.isEmpty) return CsvParseResult([], 0, {});
  final header = lines.first.map(_norm).toList();

  int? find(List<String> names) {
    for (final n in names) {
      final i = header.indexWhere((h) => h == n || h.contains(n));
      if (i >= 0) return i;
    }
    return null;
  }

  final iDate = find(['data', 'date']);
  final iAmount = find([
    'importo',
    'amount',
    'valore',
    'saldo movimento',
    'total',
  ]);
  final iIn = find(['entrate', 'entrata', 'avere', 'income', 'credit']);
  final iOut = find(['uscite', 'uscita', 'dare', 'expense', 'debit']);
  final iNote = find([
    'descrizione',
    'note',
    'causale',
    'dettaglio',
    'description',
    'memo',
  ]);
  final iCat = find(['categoria', 'category']);
  final iAcc = find(['conto', 'account']);
  final iTr = find(['giroconto', 'trasferimento', 'transfer']);

  final cols = <String, String>{
    if (iDate != null) 'Data': lines.first[iDate],
    if (iAmount != null) 'Importo': lines.first[iAmount],
    if (iIn != null) 'Entrate': lines.first[iIn],
    if (iOut != null) 'Uscite': lines.first[iOut],
    if (iNote != null) 'Descrizione': lines.first[iNote],
    if (iCat != null) 'Categoria': lines.first[iCat],
    if (iAcc != null) 'Conto': lines.first[iAcc],
    if (iTr != null) 'Giroconto': lines.first[iTr],
  };
  if (iDate == null || (iAmount == null && iIn == null && iOut == null)) {
    return CsvParseResult([], lines.length - 1, cols);
  }

  String? cell(List<String> r, int? i) =>
      (i == null || i >= r.length) ? null : r[i].trim();

  final rows = <ImportRow>[];
  var skipped = 0;
  for (final r in lines.skip(1)) {
    final date = parseDate(cell(r, iDate) ?? '');
    int? cents;
    if (iAmount != null) {
      cents = parseCents(cell(r, iAmount) ?? '');
    } else {
      final inc = parseCents(cell(r, iIn) ?? '') ?? 0;
      final out = parseCents(cell(r, iOut) ?? '') ?? 0;
      cents = (inc != 0 || out != 0) ? inc.abs() - out.abs() : null;
    }
    if (date == null || cents == null || cents == 0) {
      skipped++;
      continue;
    }
    String? nz(String? s) => (s == null || s.isEmpty) ? null : s;
    final note = cell(r, iNote) ?? '';
    final category = cleanCategory(cell(r, iCat));
    final lower = note.toLowerCase();
    final adjust =
        (lower.startsWith('introdotto il resto') ||
            lower.startsWith('entered balance')) &&
        (category == null || category.toLowerCase() == 'generico');
    rows.add(
      ImportRow(
        date: date,
        cents: cents,
        note: note,
        category: category,
        account: nz(cell(r, iAcc)),
        transferTo: nz(cell(r, iTr)),
        isBalanceAdjust: adjust,
      ),
    );
  }
  return CsvParseResult(rows, skipped, cols);
}

/// "Alloggio\Bollette" -> "Alloggio › Bollette"; categoria vuota o eliminata -> null.
String? cleanCategory(String? raw) {
  final t = (raw ?? '').trim();
  if (t.isEmpty) return null;
  // Categoria eliminata in HomeMoney (testo non latino): nessuna categoria.
  if (RegExp(r'[\u0400-\u04FF]').hasMatch(t)) return null;
  return t
      .split('\\')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .join(' › ');
}

String _norm(String s) => s.trim().toLowerCase().replaceAll('﻿', '');

/// dd/MM/yyyy, dd-MM-yyyy, dd.MM.yyyy, yyyy-MM-dd, dd/MM/yy (anche con ora).
DateTime? parseDate(String s) {
  final t = s.trim().split(' ').first.split('T').first;
  var m = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(t);
  if (m != null)
    return _ymd(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  m = RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{2,4})$').firstMatch(t);
  if (m != null) {
    var y = int.parse(m[3]!);
    if (y < 100) y += 2000;
    return _ymd(y, int.parse(m[2]!), int.parse(m[1]!));
  }
  return null;
}

DateTime? _ymd(int y, int mo, int d) {
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
  final dt = DateTime(y, mo, d);
  return dt.month == mo ? dt : null;
}

/// Spezza il testo in record e campi: gestisce virgolette, separatore automatico.
List<List<String>> _records(String text) {
  final src = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final firstLine = src
      .split('\n')
      .firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
  final delim = [';', '\t', ',']
      .map((d) => MapEntry(d, d.allMatches(firstLine).length))
      .reduce((a, b) => b.value > a.value ? b : a)
      .key;

  final out = <List<String>>[];
  var row = <String>[];
  final cur = StringBuffer();
  var quoted = false;
  for (var i = 0; i < src.length; i++) {
    final c = src[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < src.length && src[i + 1] == '"') {
          cur.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cur.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == delim) {
      row.add(cur.toString());
      cur.clear();
    } else if (c == '\n') {
      row.add(cur.toString());
      cur.clear();
      if (row.any((f) => f.trim().isNotEmpty)) out.add(row);
      row = <String>[];
    } else {
      cur.write(c);
    }
  }
  row.add(cur.toString());
  if (row.any((f) => f.trim().isNotEmpty)) out.add(row);
  return out;
}
