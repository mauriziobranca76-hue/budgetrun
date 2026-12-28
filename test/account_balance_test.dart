import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/ui/accounts_page.dart';

void main() {
  test('conto nuovo: il valore inserito è il saldo iniziale', () {
    expect(initialFor(entered: 50000), 50000);
  });

  test('correzione: il saldo attuale diventa quello inserito', () {
    // iniziale 1000, movimenti -300 => saldo attuale 700. Voglio 1000 => iniziale 1300.
    final newInitial = initialFor(
      entered: 1000,
      currentBalance: 700,
      oldInitial: 1000,
    );
    expect(newInitial, 1300);
    expect(newInitial + (-300), 1000);
  });

  test('saldo invariato: l\'iniziale non cambia', () {
    expect(
      initialFor(entered: 700, currentBalance: 700, oldInitial: 1000),
      1000,
    );
  });
}
