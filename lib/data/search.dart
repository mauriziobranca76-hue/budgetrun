import 'database.dart';

/// Filtri della ricerca movimenti. Tutto ciò che è null/vuoto non filtra.
class SearchFilters {
  const SearchFilters({
    this.text = '',
    this.accountId,
    this.categoryId,
    this.kind,
    this.from,
    this.to,
    this.amountCents,
    this.tolerance = 0.10,
    this.includePlanned = true,
  });

  /// Parole cercate in nota, categoria e conto (tutte devono comparire).
  final String text;
  final String? accountId, categoryId;

  /// 'expense' | 'income' | 'transfer'
  final String? kind;
  final DateTime? from, to;

  /// Importo indicativo: trova i movimenti entro ± [tolerance] (0.10 = 10%).
  final int? amountCents;
  final double tolerance;
  final bool includePlanned;
}

String _norm(String s) => s.toLowerCase().trim();

/// Movimenti che soddisfano [f], dal più recente. [accountNames] e [categoryNames] servono
/// per cercare il testo anche nei nomi.
List<Transaction> searchTransactions(
  Iterable<Transaction> all,
  SearchFilters f, {
  Map<String, String> accountNames = const {},
  Map<String, String> categoryNames = const {},
}) {
  final words = _norm(f.text)
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  final end = f.to == null
      ? null
      : DateTime(f.to!.year, f.to!.month, f.to!.day, 23, 59, 59);
  final start = f.from == null
      ? null
      : DateTime(f.from!.year, f.from!.month, f.from!.day);
  final lo = f.amountCents == null
      ? null
      : (f.amountCents! * (1 - f.tolerance)).floor();
  final hi = f.amountCents == null
      ? null
      : (f.amountCents! * (1 + f.tolerance)).ceil();

  final out = all.where((t) {
    if (t.deleted) return false;
    if (!f.includePlanned && t.planned) return false;
    if (f.kind != null && t.kind != f.kind) return false;
    if (f.accountId != null &&
        t.accountId != f.accountId &&
        t.toAccountId != f.accountId)
      return false;
    if (f.categoryId != null && t.categoryId != f.categoryId) return false;
    if (start != null && t.date.isBefore(start)) return false;
    if (end != null && t.date.isAfter(end)) return false;
    if (lo != null && (t.amountCents < lo || t.amountCents > hi!)) return false;
    if (words.isNotEmpty) {
      final hay = _norm(
        [
          t.note,
          categoryNames[t.categoryId] ?? '',
          accountNames[t.accountId] ?? '',
          accountNames[t.toAccountId] ?? '',
        ].join(' '),
      );
      if (!words.every(hay.contains)) return false;
    }
    return true;
  }).toList()..sort((a, b) => b.date.compareTo(a.date));
  return out;
}
