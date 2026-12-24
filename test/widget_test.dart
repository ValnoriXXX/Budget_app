import 'package:apka_budzet/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('BudgetApp uruchamia się i pokazuje pusty stan miesiąca', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BudgetApp());
    await tester.pumpAndSettle();

    expect(find.text('Dodaj budżet na ten miesiąc'), findsOneWidget);
  });
}