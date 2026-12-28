/// Mese di competenza ("2027-01") con giorno di inizio periodo configurabile.
///
/// Con [startDay] = 26 il periodo "2027-01" va dal 26/12/2026 al 25/01/2027:
/// una spesa del 26/12 appartiene a gennaio, una del 25/12 a dicembre.
class Period {
  const Period(this.year, this.month);

  final int year;
  final int month;

  /// Periodo a cui appartiene [date] in base al giorno di inizio [startDay].
  factory Period.forDate(DateTime date, {int startDay = 1}) {
    if (startDay <= 1 || date.day < startDay)
      return Period(date.year, date.month);
    return Period(date.year, date.month).next;
  }

  /// Da "2027-01".
  factory Period.parse(String key) {
    final p = key.split('-');
    return Period(int.parse(p[0]), int.parse(p[1]));
  }

  String get key => '$year-${month.toString().padLeft(2, '0')}';

  Period get next =>
      month == 12 ? Period(year + 1, 1) : Period(year, month + 1);
  Period get previous =>
      month == 1 ? Period(year - 1, 12) : Period(year, month - 1);

  /// Primo giorno (incluso) del periodo.
  DateTime start({int startDay = 1}) {
    if (startDay <= 1) return DateTime(year, month, 1);
    final p = previous;
    return DateTime(p.year, p.month, _clamp(p.year, p.month, startDay));
  }

  /// Ultimo giorno (incluso) del periodo.
  DateTime end({int startDay = 1}) {
    if (startDay <= 1) return DateTime(year, month + 1, 0);
    final n = next.start(startDay: startDay);
    return DateTime(n.year, n.month, n.day - 1);
  }

  static int _clamp(int y, int m, int day) {
    final last = DateTime(y, m + 1, 0).day;
    return day > last ? last : day;
  }

  @override
  bool operator ==(Object other) =>
      other is Period && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => key;
}
