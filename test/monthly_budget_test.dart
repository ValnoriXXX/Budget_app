import 'package:apka_budzet/models/budget_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MonthlyBudget - obliczenia', () {
    test(
      'isBudgetSet poprawnie rozpoznaje ustawiony i nieustawiony budżet',
      () {
        expect(MonthlyBudget(year: 2026, month: 12).isBudgetSet, isFalse);
        expect(
          MonthlyBudget(year: 2026, month: 12, initialBudget: 0).isBudgetSet,
          isFalse,
        );
        expect(
          MonthlyBudget(year: 2026, month: 12, initialBudget: -100).isBudgetSet,
          isFalse,
        );
        expect(
          MonthlyBudget(year: 2026, month: 12, initialBudget: 1500).isBudgetSet,
          isTrue,
        );
      },
    );

    test(
      'totalExpenses i totalInvestments poprawnie rozdzielają kategorie',
      () {
        // Arrange (przygotowanie danych)
        final budget = MonthlyBudget(
          year: 2026,
          month: 12,
          initialBudget: 2000,
          transactions: [
            BudgetTransaction(
              id: '1',
              title: 'Zakupy',
              price: 100.25,
              subCategory: SubCategory.groceries,
              date: DateTime(2026, 12, 1),
            ),
            BudgetTransaction(
              id: '2',
              title: 'Prąd',
              price: 250.75,
              subCategory: SubCategory.bills,
              date: DateTime(2026, 12, 2),
            ),
            BudgetTransaction(
              id: '3',
              title: 'Akcje',
              price: 500.0,
              subCategory: SubCategory.stocks,
              date: DateTime(2026, 12, 3),
            ),
            BudgetTransaction(
              id: '4',
              title: 'IKE',
              price: 200.50,
              subCategory: SubCategory.etf,
              date: DateTime(2026, 12, 4),
            ),
          ],
        );

        // Act & Assert (wykonanie i weryfikacja)
        expect(budget.totalExpenses, closeTo(351.00, 0.001));
        expect(budget.totalInvestments, closeTo(700.50, 0.001));
      },
    );

    test('freeFunds zwraca różnicę po odjęciu wydatków i inwestycji', () {
      // Arrange
      final budget = MonthlyBudget(
        year: 2026,
        month: 12,
        initialBudget: 1000.0,
        transactions: [
          BudgetTransaction(
            id: '1',
            title: 'Zakupy',
            price: 120.40,
            subCategory: SubCategory.groceries,
            date: DateTime(2026, 12, 10),
          ),
          BudgetTransaction(
            id: '2',
            title: 'Akcje',
            price: 300.10,
            subCategory: SubCategory.stocks,
            date: DateTime(2026, 12, 11),
          ),
        ],
      );

      // Act
      final result = budget.freeFunds;

      // Assert (closeTo zabezpiecza przed błędem arytmetyki double)
      expect(result, closeTo(579.50, 0.001));
    });

    test('freeFunds zwraca 0 przy braku budżetu lub przekroczeniu limitu', () {
      // Arrange
      final noBudget = MonthlyBudget(year: 2026, month: 12);
      final overBudget = MonthlyBudget(
        year: 2026,
        month: 12,
        initialBudget: 100.0,
        transactions: [
          BudgetTransaction(
            id: '1',
            title: 'Duży wydatek',
            price: 150.0,
            subCategory: SubCategory.bills,
            date: DateTime(2026, 12, 5),
          ),
        ],
      );

      // Act & Assert
      expect(noBudget.freeFunds, 0.0);
      expect(overBudget.freeFunds, 0.0);
    });

    test('subCategoryTotals sumuje wpisy z tej samej podkategorii', () {
      // Arrange
      final budget = MonthlyBudget(
        year: 2026,
        month: 12,
        initialBudget: 1000,
        transactions: [
          BudgetTransaction(
            id: '1',
            title: 'Zakupy 1',
            price: 40.0,
            subCategory: SubCategory.groceries,
            date: DateTime(2026, 12, 1),
          ),
          BudgetTransaction(
            id: '2',
            title: 'Zakupy 2',
            price: 60.5,
            subCategory: SubCategory.groceries,
            date: DateTime(2026, 12, 2),
          ),
          BudgetTransaction(
            id: '3',
            title: 'Rachunki',
            price: 120.0,
            subCategory: SubCategory.bills,
            date: DateTime(2026, 12, 3),
          ),
        ],
      );

      // Act
      final totals = budget.subCategoryTotals;

      // Assert
      expect(totals.length, 2);
      expect(totals[SubCategory.groceries], closeTo(100.5, 0.001));
      expect(totals[SubCategory.bills], closeTo(120.0, 0.001));
    });
  });

  group('MonthlyBudget - serializacja JSON', () {
    test('toJson i fromJson wiernie odtwarzają cały budżet i transakcję', () {
      // Arrange
      final originalDate = DateTime(2026, 12, 10, 14, 30);
      final original = MonthlyBudget(
        year: 2026,
        month: 12,
        initialBudget: 2500.50,
        transactions: [
          BudgetTransaction(
            id: 'tx-1',
            title: 'Zakupy spożywcze',
            price: 89.99,
            subCategory: SubCategory.groceries,
            date: originalDate,
          ),
        ],
      );

      // Act
      final restored = MonthlyBudget.fromJson(original.toJson());

      // Assert
      expect(restored.year, 2026);
      expect(restored.month, 12);
      expect(restored.initialBudget, closeTo(2500.50, 0.001));
      expect(restored.transactions.length, 1);

      final tx = restored.transactions.first;
      expect(tx.id, 'tx-1');
      expect(tx.title, 'Zakupy spożywcze');
      expect(tx.price, closeTo(89.99, 0.001));
      expect(tx.subCategory, SubCategory.groceries);
      expect(tx.date, originalDate);
    });

    test('fromJson używa groceries dla nieznanej kategorii i pustej listy gdy brak transakcji', () {
      // Arrange
      final txJson = {
        'id': 'tx-old',
        'title': 'Stary wpis',
        'price': 50,
        'subCategory': 'nieistniejaca_kategoria',
        'date': '2026-12-01T10:00:00.000',
      };
      final budgetJson = {'year': 2026, 'month': 12, 'initialBudget': 500};

      // Act
      final tx = BudgetTransaction.fromJson(txJson);
      final budget = MonthlyBudget.fromJson(budgetJson);

      // Assert
      expect(tx.subCategory, SubCategory.groceries);
      expect(tx.price, 50.0);
      expect(budget.transactions, isEmpty);
    });
  });
}
