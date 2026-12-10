import 'package:flutter/material.dart';

import '../models/budget_models.dart';
import '../theme/app_colors.dart';

// Panel wysuwany z legendą
class BudgetLegendSheet extends StatelessWidget {
  final MonthlyBudget budget;
  final int chartIndex;

  const BudgetLegendSheet({
    super.key,
    required this.budget,
    required this.chartIndex,
  });

  //funkcja pomocnicza do rysowania pojedynczego wiersza legendy
  Widget _buildLegendsRow(String title, double price, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              radius: 8,
            ), //mala kropka w kolorze danej kategorii
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, color: AppColors.appBarText),
            ),
          ],
        ),
        Text(
          '${price.toStringAsFixed(2)} PLN',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.appBarText,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Szary uchwyt
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Legenda i kwoty',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.appBarText,
              ),
            ),
            const SizedBox(height: 24),

            Flexible(
              child: SingleChildScrollView(
                child: chartIndex == 0
                    ? Column(
                        children: [
                          _buildLegendsRow(
                            'Wolne Środki',
                            budget.freeFunds,
                            AppColors.freeFunds,
                          ),
                          const Divider(height: 24),
                          _buildLegendsRow(
                            'Wydatki',
                            budget.totalExpenses,
                            AppColors.expense,
                          ),
                          const Divider(height: 24),
                          _buildLegendsRow(
                            'Inwestycje',
                            budget.totalInvestments,
                            AppColors.investment,
                          ),
                        ],
                      )
                    : Column(
                        children: budget.subCategoryTotals.entries.map((entry) {
                          return Column(
                            children: [
                              _buildLegendsRow(
                                entry.key.label,
                                entry.value,
                                entry.key.color,
                              ),
                              const Divider(height: 24),
                            ],
                          );
                        }).toList(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
