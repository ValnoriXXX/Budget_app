import 'package:apka_budzet/dialogs/set_budget_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpSetBudgetDialog(
  WidgetTester tester, {
  double? initialBudget,
  double minRequiredBudget = 0,
  required void Function(double) onSave,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => SetBudgetDialog(
                  monthName: 'Grudzień',
                  year: 2026,
                  initialBudget: initialBudget,
                  minRequiredBudget: minRequiredBudget,
                  onSave: onSave,
                ),
              );
            },
            child: const Text('Otwórz'),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Otwórz'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('pokazuje błąd przy pustej lub zerowej kwocie i nie zapisuje', (
    tester,
  ) async {
    double? savedAmount;
    await _pumpSetBudgetDialog(tester, onSave: (value) => savedAmount = value);

    await tester.tap(find.text('Zapisz'));
    await tester.pump();
    expect(find.text('Wpisz poprawną kwotę większą od 0.'), findsOneWidget);
    expect(savedAmount, isNull);

    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text('Zapisz'));
    await tester.pump();
    expect(find.text('Wpisz poprawną kwotę większą od 0.'), findsOneWidget);
    expect(savedAmount, isNull);
  });

  testWidgets('blokuje kwotę mniejszą niż już wydane środki', (tester) async {
    double? savedAmount;
    await _pumpSetBudgetDialog(
      tester,
      initialBudget: 500,
      minRequiredBudget: 300,
      onSave: (value) => savedAmount = value,
    );

    await tester.enterText(find.byType(TextField), '200');
    await tester.tap(find.text('Zapisz'));
    await tester.pump();

    expect(
      find.text('Budżet musi wynosić minimum 300.00 PLN'),
      findsOneWidget,
    );
    expect(savedAmount, isNull);
  });

  testWidgets('akceptuje przecinek i dokładny limit mimo błędu double (0.1 + 0.2)', (
    tester,
  ) async {
    double? savedAmount;
    await _pumpSetBudgetDialog(
      tester,
      minRequiredBudget: 0.1 + 0.2,
      onSave: (value) => savedAmount = value,
    );

    await tester.enterText(find.byType(TextField), '0,30');
    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();

    expect(savedAmount, closeTo(0.30, 0.001));
    expect(find.byType(SetBudgetDialog), findsNothing);
  });
}