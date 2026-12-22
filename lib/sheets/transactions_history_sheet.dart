import 'package:flutter/material.dart';

import '../models/budget_models.dart';
import '../theme/app_colors.dart';

// Panel wysuwany z historią transakcji lub transakcjami z wybranej kategorii
class TransactionsHistorySheet extends StatefulWidget {
  final MonthlyBudget budget;
  final SubCategory? filterCategory;
  final VoidCallback onTransactionsChanged;

  const TransactionsHistorySheet({
    super.key,
    required this.budget,
    this.filterCategory,
    required this.onTransactionsChanged,
  });

  @override
  State<TransactionsHistorySheet> createState() =>
      _TransactionsHistorySheetState();
}

class _TransactionsHistorySheetState extends State<TransactionsHistorySheet> {
  final Set<String> _selectedTransaction = {};

  @override
  Widget build(BuildContext context) {
    // Wyciągamy z budżetu wszystkie transakcje lub tylko pasujące do klikniętej kategorii
    final transactions = (widget.filterCategory == null
            ? widget.budget.transactions
            : widget.budget.transactions
                .where((tx) => tx.subCategory == widget.filterCategory))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    // DraggableScrollableSheet pozwala płynnie przewijać długą listę wewnątrz panelu
    return DraggableScrollableSheet(
      initialChildSize: 0.6, // Panel zajmie na start 60% ekranu
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 24),

              // Tytuł: ogólny lub kolorowa ikona i nazwa wybranej kategorii
              if (widget.filterCategory == null)
                const Text(
                  'Historia transakcji',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.appBarText,
                  ),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      backgroundColor: widget.filterCategory!.color,
                      radius: 12,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      widget.filterCategory!.label,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.appBarText,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),

              // Przewijana lista z transakcjami
              Expanded(
                child: transactions.isEmpty
                    ? Center(
                        child: Text(
                          widget.filterCategory == null
                              ? 'Brak wpisów w tym miesiącu.'
                              : 'Brak transakcji.',
                          style: const TextStyle(color: AppColors.subText),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final tx = transactions[index];
                          final isSelected = _selectedTransaction.contains(
                            tx.id,
                          );
                          final formattedDate =
                              '${tx.date.day.toString().padLeft(2, '0')}.${tx.date.month.toString().padLeft(2, '0')}.${tx.date.year}';
                          return Card(
                            color: isSelected
                                ? AppColors.expense.withValues(alpha: 0.15)
                                : AppColors.monthBar,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.expense
                                    : Colors.transparent,
                                width: 1,
                              ),
                            ),
                            child: ListTile(
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    _selectedTransaction.remove(tx.id);
                                  } else {
                                    _selectedTransaction.add(tx.id);
                                  }
                                });
                              },
                              leading: widget.filterCategory == null
                                  ? CircleAvatar(
                                      backgroundColor: tx.subCategory.color,
                                      radius: 12,
                                    )
                                  : null,
                              title: Text(
                                tx.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.appBarText,
                                ),
                              ),
                              subtitle: Text(
                                formattedDate,
                                style: const TextStyle(
                                  color: AppColors.subText,
                                ),
                              ),
                              trailing: isSelected
                                  ? const Icon(
                                      Icons.check_circle,
                                      color: AppColors.expense,
                                    )
                                  : Text(
                                      '${tx.price.toStringAsFixed(2)} PLN',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: AppColors.appBarText,
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
              ),

              // Obsługa usuwania transakcji
              if (_selectedTransaction.isNotEmpty) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.expense,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(
                      double.infinity,
                      50,
                    ), // Rozciąga przycisk na całą szerokość
                  ),
                  onPressed: () {
                    setState(() {
                      // Usuwamy z głównego budżetu i czyścimy zaznaczenie w panelu
                      widget.budget.transactions.removeWhere(
                        (tx) => _selectedTransaction.contains(tx.id),
                      );
                      _selectedTransaction.clear();
                    });
                    // Odświeżamy ekran główny, żeby przeliczył wykresy i wolne środki
                    widget.onTransactionsChanged();
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                  label: Text(
                    'Usuń (${_selectedTransaction.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
