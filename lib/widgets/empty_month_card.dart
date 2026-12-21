import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// Karta wyświetlana, gdy dla wybranego miesiąca nie ustawiono jeszcze budżetu
class EmptyMonthCard extends StatelessWidget {
  final String monthName;
  final int year;
  // Funkcja zwrotna uruchamiana po kliknięciu przycisku dodawania budżetu
  final VoidCallback onAddBudget;

  const EmptyMonthCard({
    super.key,
    required this.monthName,
    required this.year,
    required this.onAddBudget,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Card(
          //widzet z zaokraglonymi rogami i cieniem
          margin: const EdgeInsets.all(24), //odpycha karte od krawedzi telfonu
          elevation: 10, //wielkosc cienia pod kartą (efekt 3D)
          color: AppColors.primaryButton,
          child: Padding(
            padding: const EdgeInsets.all(
              32,
            ), //odpycha napis i ikone od krawedzi karty
            child: Column(
              mainAxisSize: MainAxisSize.min, //karta ma być tak wysoka jak jej zawartosc nie na caly ekran
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 64,
                  color: AppColors.appBarText,
                ),
                const SizedBox(height: 16), //pusty odstęp (w pionie bo collumn)
                Text(
                  'Brak budżetu na $monthName $year',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.appBarText,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Zacznij od określenia kwoty, jaką dysponujesz w tym miesiącu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.subText),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.pageBackground,
                    foregroundColor: AppColors.appBarText,
                  ),
                  onPressed: onAddBudget,
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Dodaj budżet na ten miesiąc',
                    style: TextStyle(color: AppColors.appBarText),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
