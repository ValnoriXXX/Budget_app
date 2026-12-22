import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../theme/app_colors.dart';
import '../models/budget_models.dart';

class SubCategoryChart extends StatefulWidget {
  final MonthlyBudget budget;
  final void Function(SubCategory) onCategorySelected;

  const SubCategoryChart({
    super.key,
    required this.budget,
    required this.onCategorySelected,
  });

  @override
  State<SubCategoryChart> createState() => _SubCategoryChartState();
}

class _SubCategoryChartState extends State<SubCategoryChart> {
  SubCategory? _touchedCategory; //zapamietuje w jaka kategorie kliknelismy
  bool _isChartDelaying = false; //blokuje wykres w trakcie animacji

  //Funkcja rysująca prawy wykres
  @override
  Widget build(BuildContext context) {
    final totals = widget.budget.subCategoryTotals;
    final totalSpent = widget.budget.totalExpenses + widget.budget.totalInvestments;

    if (totals.isEmpty || totalSpent <= 0) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: Text(
            'Dodaj pierwszą transakcję.',
            style: TextStyle(color: AppColors.appBarText),
          ),
        ),
      );
    }

    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          pieTouchData: PieTouchData(
            touchCallback: (FlTouchEvent event, pieTouchResponse) {
              //reagujemy tylko na pojedyczne pelne klikniecie gdy nie ma blokady
              if (event is FlTapUpEvent && !_isChartDelaying) {
                final touchedIndex =
                    pieTouchResponse?.touchedSection?.touchedSectionIndex;

                if (touchedIndex != null && touchedIndex >= 0) {
                  // Odszukujemy, jaka to kategoria na podstawie indeksu wycinka
                  final category = totals.keys.elementAt(touchedIndex);

                  setState(() {
                    _touchedCategory = category;
                    _isChartDelaying = true; // Włączamy blokadę na 1 sekundę
                  });

                  // Odliczamy sekunde, pozwalamy fl_chart zrobić animację i otwieramy panel
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (!mounted) return;
                    setState(() {
                      _touchedCategory =
                          null; // Cofa animację wykresu (chowa wycinek)
                      _isChartDelaying = false; // Zdejmuje blokadę
                    });
                    widget.onCategorySelected(category);
                  });
                }
              }
            },
          ),
          sectionsSpace: 4,
          centerSpaceRadius: 40,
          sections: totals.entries.map((entry) {
            final category = entry.key; //podkategoria
            final amount = entry.value; //wydane srodki
            final percentage =
                (amount / totalSpent) *
                100; //jaki % wydatkow to dana podkategoria

            //sprawdzamy czy konkretny wycinek został kliknięty i jeśli tak to zwiększamy promien
            final isTouched = category == _touchedCategory;
            final radius = isTouched ? 60.0 : 50.0;

            String titleText;
            if (percentage > 0 && percentage < 1) {
              titleText = '<1%';
            } else {
              titleText = '${percentage.toStringAsFixed(0)}%';
            }

            final showTitle =
                percentage >=
                3; //jesli wycinek ma >= 3% to nie pokazujemy tytulu

            return PieChartSectionData(
              value: amount,
              color: category.color,
              radius: radius,
              showTitle: showTitle,
              title: titleText,
              titleStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            );
          }).toList(),
        ),
        //parametry animacji (plynne wysuwanie)
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ),
    );
  }
}
