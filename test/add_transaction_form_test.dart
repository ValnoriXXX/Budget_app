import 'package:apka_budzet/models/budget_models.dart';
import 'package:apka_budzet/widgets/add_transaction_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpAddTransactionForm(
  WidgetTester tester, {
  double availableFunds = 500,
  required void Function(String, double, SubCategory) onSave,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AddTransactionForm(
              availableFunds: availableFunds,
              onSave: onSave,
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _selectCategory(WidgetTester tester, String label) async {
  await tester.tap(find.text('Kliknij, by wyszukać...'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextField, 'Wyszukaj kategorię...'),
    label,
  );
  await tester.pump();
  await tester.tap(find.widgetWithText(ListTile, label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('kolejno waliduje opis, kwotę i wybór kategorii', (tester) async {
    var wasSaved = false;
    await _pumpAddTransactionForm(tester, onSave: (_, _, _) => wasSaved = true);

    // 1. Pusty opis (same spacje)
    await tester.enterText(
      find.widgetWithText(TextField, 'Krótki opis transakcji'),
      '   ',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Dodaj transakcję'));
    await tester.pump();
    expect(find.text('Wpisz opis transakcji.'), findsOneWidget);

    // 2. Błędna kwota
    await tester.enterText(
      find.widgetWithText(TextField, 'Krótki opis transakcji'),
      'Kawa',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Kwota (zł)'), '0');
    await tester.tap(find.widgetWithText(FilledButton, 'Dodaj transakcję'));
    await tester.pump();
    expect(find.text('Wpisz poprawną kwotę większą od 0.'), findsOneWidget);

    // 3. Brak wybranej kategorii
    await tester.enterText(find.widgetWithText(TextField, 'Kwota (zł)'), '15');
    await tester.tap(find.widgetWithText(FilledButton, 'Dodaj transakcję'));
    await tester.pump();
    expect(find.text('Wybierz kategorię transakcji.'), findsOneWidget);
    expect(wasSaved, isFalse);
  });

  testWidgets('pokazuje komunikat gdy wyszukiwarka nie znajdzie kategorii', (
    tester,
  ) async {
    await _pumpAddTransactionForm(tester, onSave: (_, _, _) {});

    await tester.tap(find.text('Kliknij, by wyszukać...'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Wyszukaj kategorię...'),
      'xyz',
    );
    await tester.pump();

    expect(find.text('Nie znaleziono kategorii.'), findsOneWidget);
  });

  testWidgets('blokuje kwotę wyższą niż dostępne środki', (tester) async {
    var wasSaved = false;
    await _pumpAddTransactionForm(
      tester,
      availableFunds: 50,
      onSave: (_, _, _) => wasSaved = true,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Krótki opis transakcji'),
      'Obiad',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Kwota (zł)'), '60');
    await _selectCategory(tester, 'Zakupy spożywcze');

    await tester.tap(find.widgetWithText(FilledButton, 'Dodaj transakcję'));
    await tester.pump();

    expect(find.text('Brak wolnych środków na koncie.'), findsOneWidget);
    expect(wasSaved, isFalse);
  });

  testWidgets('przycina opis, obsługuje przecinek i dokładną resztę budżetu', (
    tester,
  ) async {
    String? savedTitle;
    double? savedPrice;
    SubCategory? savedCategory;

    await _pumpAddTransactionForm(
      tester,
      // W IEEE 754: 0.3 - 0.1 == 0.19999999999999998 (surowe > by zablokowało 0.20!)
      availableFunds: 0.3 - 0.1,
      onSave: (title, price, category) {
        savedTitle = title;
        savedPrice = price;
        savedCategory = category;
      },
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Krótki opis transakcji'),
      '  Bułki  ',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Kwota (zł)'),
      '0,20',
    );
    await _selectCategory(tester, 'Zakupy spożywcze');

    await tester.tap(find.widgetWithText(FilledButton, 'Dodaj transakcję'));
    await tester.pump();

    expect(savedTitle, 'Bułki');
    expect(savedPrice, closeTo(0.20, 0.001));
    expect(savedCategory, SubCategory.groceries);
  });
}
