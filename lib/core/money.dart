import 'package:intl/intl.dart';

final _fmt = NumberFormat.currency(locale: 'it_IT', symbol: '€');

String formatCents(int cents) => _fmt.format(cents / 100);

/// "12,50" / "12.5" / "1.234,56" -> centesimi; null se non valido.
int? parseCents(String input) {
  var s = input.trim().replaceAll('€', '').replaceAll(' ', '');
  if (s.isEmpty) return null;
  if (s.contains(',')) {
    s = s.replaceAll('.', '').replaceAll(',', '.');
  }
  final v = double.tryParse(s);
  if (v == null || v.isNaN || v.isInfinite) return null;
  return (v * 100).round();
}

const monthNames = [
  'Gennaio',
  'Febbraio',
  'Marzo',
  'Aprile',
  'Maggio',
  'Giugno',
  'Luglio',
  'Agosto',
  'Settembre',
  'Ottobre',
  'Novembre',
  'Dicembre',
];
