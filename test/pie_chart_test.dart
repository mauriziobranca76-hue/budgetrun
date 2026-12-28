import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/ui/pie_chart.dart';

void main() {
  testWidgets('il grafico mostra totale, percentuali e legenda', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpendingPie(
            slices: const [
              PieSlice('Spesa', 7500, Colors.green),
              PieSlice('Bar', 2500, Colors.red),
            ],
            format: (c) => '${c / 100} €',
          ),
        ),
      ),
    );
    expect(find.text('100.0 €'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('Spesa'), findsOneWidget);
  });
}
