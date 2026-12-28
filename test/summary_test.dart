import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/core/summary.dart';

void main() {
  const p = '2027-01';
  final txs = [
    const TxLite(
      kind: TxKind.income,
      accountId: 'bank',
      amountCents: 200000,
      period: p,
    ),
    const TxLite(
      kind: TxKind.expense,
      accountId: 'bank',
      amountCents: 50000,
      period: p,
    ),
    const TxLite(
      kind: TxKind.expense,
      accountId: 'cash',
      amountCents: 3000,
      period: p,
    ),
    const TxLite(
      kind: TxKind.transfer,
      accountId: 'bank',
      toAccountId: 'cash',
      amountCents: 10000,
      period: p,
    ),
    const TxLite(
      kind: TxKind.expense,
      accountId: 'bank',
      amountCents: 9999,
      period: '2027-02',
    ),
  ];

  test('tutti i conti: i giroconti interni non contano', () {
    final s = summarize(txs, period: p);
    expect(s.incomeCents, 200000);
    expect(s.expenseCents, 53000);
    expect(s.netCents, 147000);
    expect(s.isPositive, isTrue);
    expect(s.cashChangeCents, 147000);
  });

  test('solo il conto bancario: il giroconto in uscita non cambia il saldo del mese', () {
    final s = summarize(txs, period: p, selected: {'bank'});
    expect(s.netCents, 150000);
    expect(s.transferOutCents, 10000);
    expect(s.cashChangeCents, 140000);
  });

  test('solo i contanti: il giroconto in entrata non è un\'entrata', () {
    final s = summarize(txs, period: p, selected: {'cash'});
    expect(s.incomeCents, 0);
    expect(s.expenseCents, 3000);
    expect(s.netCents, -3000);
    expect(s.isPositive, isFalse);
    expect(s.transferInCents, 10000);
    expect(s.cashChangeCents, 7000);
  });

  test('due conti selezionati insieme: giroconto neutro', () {
    final s = summarize(txs, period: p, selected: {'bank', 'cash'});
    expect(s.transferInCents, 0);
    expect(s.transferOutCents, 0);
    expect(s.netCents, 147000);
  });

  test('saldo conto con giroconti', () {
    expect(
      accountBalance('bank', 100000, txs),
      100000 + 200000 - 50000 - 10000 - 9999,
    );
    expect(accountBalance('cash', 0, txs), -3000 + 10000);
  });

  test('saldo attuale: i movimenti futuri non contano', () {
    final today = DateTime(2027, 1, 10);
    final list = [
      TxLite(
        kind: TxKind.expense,
        accountId: 'a',
        amountCents: 1000,
        date: DateTime(2027, 1, 5),
      ),
      TxLite(
        kind: TxKind.expense,
        accountId: 'a',
        amountCents: 5000,
        date: DateTime(2027, 2, 1),
      ), // futuro
      TxLite(
        kind: TxKind.expense,
        accountId: 'a',
        amountCents: 700,
        date: DateTime(2027, 1, 10),
      ), // oggi
    ];
    expect(accountBalance('a', 10000, list, asOf: today), 8300);
    expect(accountBalance('a', 10000, list), 3300);
  });

  test(
    'i previsti non contano nei totali né nel saldo, ma hanno una voce a parte',
    () {
      final list = [
        const TxLite(
          kind: TxKind.expense,
          accountId: 'a',
          amountCents: 1000,
          period: '2027-01',
        ),
        const TxLite(
          kind: TxKind.expense,
          accountId: 'a',
          amountCents: 5000,
          period: '2027-01',
          planned: true,
        ),
        const TxLite(
          kind: TxKind.income,
          accountId: 'a',
          amountCents: 2000,
          period: '2027-01',
          planned: true,
        ),
      ];
      final s = summarize(list, period: '2027-01');
      expect(s.expenseCents, 1000);
      expect(s.incomeCents, 0);
      expect(s.plannedExpenseCents, 5000);
      expect(s.plannedIncomeCents, 2000);
      expect(accountBalance('a', 10000, list), 9000);
    },
  );

  test('il mese in positivo/negativo conta anche i previsti', () {
    final list = [
      const TxLite(
        kind: TxKind.income,
        accountId: 'a',
        amountCents: 100000,
        period: '2027-01',
      ),
      const TxLite(
        kind: TxKind.expense,
        accountId: 'a',
        amountCents: 20000,
        period: '2027-01',
      ),
      const TxLite(
        kind: TxKind.expense,
        accountId: 'a',
        amountCents: 150000,
        period: '2027-01',
        planned: true,
      ),
    ];
    final s = summarize(list, period: '2027-01');
    expect(s.netCents, 80000); // solo il confermato
    expect(s.projectedNetCents, -70000); // con la spesa prevista
    expect(s.isPositive, isFalse);
  });

  test(
    'messo da parte: il giroconto segnato si scala dal mese, anche se previsto',
    () {
      final s = summarize(const [
        TxLite(
          kind: TxKind.income,
          accountId: 'bank',
          amountCents: 200000,
          period: p,
        ),
        TxLite(
          kind: TxKind.transfer,
          accountId: 'bank',
          toAccountId: 'sella',
          amountCents: 100000,
          period: p,
          saving: true,
        ),
        TxLite(
          kind: TxKind.transfer,
          accountId: 'bank',
          toAccountId: 'sella',
          amountCents: 30000,
          period: p,
          planned: true,
          saving: true,
        ),
        // Giroconto normale (non segnato): non cambia il residuo.
        TxLite(
          kind: TxKind.transfer,
          accountId: 'bank',
          toAccountId: 'sella',
          amountCents: 5000,
          period: p,
        ),
      ], period: p);
      expect(s.savingCents, 100000);
      expect(s.plannedSavingCents, 30000);
      expect(s.projectedNetCents, 70000); // 2000 - 1000 - 300
    },
  );
}
