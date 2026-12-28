enum TxKind { income, expense, transfer }

/// Movimento ridotto ai soli campi che servono per i conteggi.
class TxLite {
  const TxLite({
    required this.kind,
    required this.accountId,
    required this.amountCents,
    this.toAccountId,
    this.period = '',
    this.date,
    this.planned = false,
    this.saving = false,
  });

  final TxKind kind;
  final String accountId;
  final String? toAccountId;

  /// Sempre positivo, in centesimi.
  final int amountCents;

  /// Mese di competenza, es. "2027-01".
  final String period;

  /// Data reale del movimento (serve per il saldo "fino a oggi").
  final DateTime? date;

  /// Previsto: non ancora confermato, non conta nei totali né nel saldo.
  final bool planned;

  /// Giroconto "messo da parte" (risparmio/investimento): toglie dal residuo del mese.
  final bool saving;
}

/// Riepilogo di un periodo per i conti selezionati.
class PeriodSummary {
  const PeriodSummary({
    required this.incomeCents,
    required this.expenseCents,
    required this.transferInCents,
    required this.transferOutCents,
    this.plannedIncomeCents = 0,
    this.plannedExpenseCents = 0,
    this.savingCents = 0,
    this.plannedSavingCents = 0,
  });

  final int incomeCents;
  final int expenseCents;

  /// Giroconti ricevuti / inviati da e verso conti NON selezionati.
  final int transferInCents;
  final int transferOutCents;

  /// Entrate e uscite previste (non confermate) del periodo.
  final int plannedIncomeCents;
  final int plannedExpenseCents;

  /// Giroconti messi da parte (confermati / previsti) dai conti selezionati.
  final int savingCents;
  final int plannedSavingCents;

  /// Saldo del mese: entrate meno uscite. I giroconti non contano.
  int get netCents => incomeCents - expenseCents;

  /// Saldo del mese comprese le entrate e uscite previste: come chiuderà il mese.
  /// Quello che hai messo da parte (anche previsto) non è a disposizione: si scala.
  int get projectedNetCents =>
      netCents +
      plannedIncomeCents -
      plannedExpenseCents -
      savingCents -
      plannedSavingCents;

  /// Il mese è in positivo contando anche i movimenti previsti.
  bool get isPositive => projectedNetCents >= 0;

  /// Variazione reale della liquidità dei conti selezionati, giroconti compresi.
  int get cashChangeCents => netCents + transferInCents - transferOutCents;
}

/// Calcola il riepilogo dei movimenti [txs] del [period] per i conti [selected].
/// [selected] vuoto = tutti i conti.
///
/// Un giroconto tra due conti entrambi selezionati (o con "tutti") non produce
/// alcun effetto: il denaro resta nel perimetro guardato.
PeriodSummary summarize(
  Iterable<TxLite> txs, {
  required String period,
  Set<String> selected = const {},
}) {
  bool inScope(String id) => selected.isEmpty || selected.contains(id);

  var income = 0, expense = 0, tIn = 0, tOut = 0, pIncome = 0, pExpense = 0;
  var saved = 0, pSaved = 0;
  for (final t in txs) {
    if (t.period != period) continue;
    if (t.planned) {
      if (inScope(t.accountId)) {
        if (t.kind == TxKind.income) pIncome += t.amountCents;
        if (t.kind == TxKind.expense) pExpense += t.amountCents;
        if (t.kind == TxKind.transfer && t.saving) pSaved += t.amountCents;
      }
      continue;
    }
    switch (t.kind) {
      case TxKind.income:
        if (inScope(t.accountId)) income += t.amountCents;
      case TxKind.expense:
        if (inScope(t.accountId)) expense += t.amountCents;
      case TxKind.transfer:
        final to = t.toAccountId;
        if (to == null) break;
        if (t.saving && inScope(t.accountId)) saved += t.amountCents;
        final from = inScope(t.accountId), dest = inScope(to);
        if (from && !dest) tOut += t.amountCents;
        if (!from && dest) tIn += t.amountCents;
    }
  }
  return PeriodSummary(
    incomeCents: income,
    expenseCents: expense,
    transferInCents: tIn,
    transferOutCents: tOut,
    plannedIncomeCents: pIncome,
    plannedExpenseCents: pExpense,
    savingCents: saved,
    plannedSavingCents: pSaved,
  );
}

/// Saldo di un conto: saldo iniziale + i suoi movimenti. Con [asOf] si contano solo
/// quelli fino a quel giorno compreso: i movimenti futuri già segnati (spese note del
/// mese dopo) non cambiano il saldo di oggi.
int accountBalance(
  String accountId,
  int initialCents,
  Iterable<TxLite> txs, {
  DateTime? asOf,
}) {
  final limit = asOf == null
      ? null
      : DateTime(asOf.year, asOf.month, asOf.day, 23, 59, 59);
  var b = initialCents;
  for (final t in txs) {
    if (t.planned) continue;
    if (limit != null && t.date != null && t.date!.isAfter(limit)) continue;
    switch (t.kind) {
      case TxKind.income:
        if (t.accountId == accountId) b += t.amountCents;
      case TxKind.expense:
        if (t.accountId == accountId) b -= t.amountCents;
      case TxKind.transfer:
        if (t.accountId == accountId) b -= t.amountCents;
        if (t.toAccountId == accountId) b += t.amountCents;
    }
  }
  return b;
}
