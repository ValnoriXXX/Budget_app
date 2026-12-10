import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/budget_models.dart';
import '../theme/app_colors.dart';

class MainBudgetChart extends StatelessWidget {
  final MonthlyBudget budget;

  const MainBudgetChart({super.key, required this.budget});

  //Funkcja rysująca lewy wykres
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height:
          220, //ograniczamy wysokosc by zysk nie rozjechal sie na caly ekran
      child: PieChart(
        PieChartData(
          //glowne ustawienia wykresu
          sectionsSpace: 4, //niewielki pusty odstep miedzy wycinkami
          centerSpaceRadius: 40, //Dziura w śroku koła (wykres pierścieniowy)
          sections: [
            //wolne srodki
            if (budget.freeFunds >
                0) //wykres nie probuje rysowac pustych kawalkow
              PieChartSectionData(
                value: budget.freeFunds,
                color: AppColors.freeFunds,
                radius: 50, //grubosc pierscienia
                // Obliczamy procent: (Wartość / Cały budżet) * 100
                title:
                    '${(budget.freeFunds / budget.initialBudget! * 100).toStringAsFixed(0)}%', //usuwamy miejsca po przecinku z obliczeń
                titleStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            //wydane srodki
            if (budget.totalExpenses >
                0) //wykres nie probuje rysowac pustych kawalkow
              PieChartSectionData(
                value: budget.totalExpenses,
                color: AppColors.expense,
                radius: 50, //grubosc pierscienia
                // Obliczamy procent: (Wartość / Cały budżet) * 100
                title:
                    '${(budget.totalExpenses / budget.initialBudget! * 100).toStringAsFixed(0)}%', //usuwamy miejsca po przecinku z obliczeń
                titleStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            //zainwestowane srodki
            if (budget.totalInvestments >
                0) //wykres nie probuje rysowac pustych kawalkow
              PieChartSectionData(
                value: budget.totalInvestments,
                color: AppColors.investment,
                radius: 50, //grubosc pierscienia
                // Obliczamy procent: (Wartość / Cały budżet) * 100
                title:
                    '${(budget.totalInvestments / budget.initialBudget! * 100).toStringAsFixed(0)}%', //usuwamy miejsca po przecinku z obliczeń
                titleStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
