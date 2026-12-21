import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/budget_models.dart';
import '../theme/app_colors.dart';

class MainBudgetChart extends StatelessWidget {
  final MonthlyBudget budget;

  const MainBudgetChart({super.key, required this.budget});

  PieChartSectionData _buildSection({
    required double value,
    required Color color,
    required double total,
  }) {
    final percentage = (value / total) * 100;
    final title = (percentage > 0 && percentage < 1)
        ? '<1%'
        : '${percentage.toStringAsFixed(0)}%';

    return PieChartSectionData(
      value: value,
      color: color,
      radius: 50,
      title: title,
      titleStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = budget.initialBudget;
    if (total == null || total <= 0) {
      return const SizedBox(height: 220);
    }

    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 40,
          sections: [
            if (budget.freeFunds > 0)
              _buildSection(
                value: budget.freeFunds,
                color: AppColors.freeFunds,
                total: total,
              ),
            if (budget.totalExpenses > 0)
              _buildSection(
                value: budget.totalExpenses,
                color: AppColors.expense,
                total: total,
              ),
            if (budget.totalInvestments > 0)
              _buildSection(
                value: budget.totalInvestments,
                color: AppColors.investment,
                total: total,
              ),
          ],
        ),
      ),
    );
  }
}