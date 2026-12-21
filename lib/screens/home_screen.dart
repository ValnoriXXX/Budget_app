import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

import '../models/budget_models.dart';

import '../widgets/main_budget_chart.dart';
import '../widgets/sub_category_chart.dart';

import '../widgets/add_transaction_form.dart';

import '../sheets/budget_legend_sheet.dart';
import '../sheets/transactions_history_sheet.dart';

import '../widgets/empty_month_card.dart';
import '../dialogs/set_budget_dialog.dart';

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

//Główna klasa widżetu
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

//Klasa State (mamy tu pamięć ekranu i jego wygląd)
class _HomeScreenState extends State<HomeScreen> {
  //pobieramy akutalny rok i miesiąc z komputera _ oznacza ze zmienna jest private
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  int _currentChartIndex = 0; //0-glowny wykres 1-wykres podkategorii
  static const List<String> _monthNames = [
    'Styczeń',
    'Luty',
    'Marzec',
    'Kwiecień',
    'Maj',
    'Czerwiec',
    'Lipiec',
    'Sierpień',
    'Wrzesień',
    'Październik',
    'Listopad',
    'Grudzień',
  ];

  //Klucz to np. 2026-6 a wartość to obiekt typu MonthlyBudget
  final Map<String, MonthlyBudget> _budgets = {};

  //getter do aktualnego miesiąca i roku
  MonthlyBudget get _currentBudget {
    final key = '$_selectedYear-$_selectedMonth';

    if (!_budgets.containsKey(key)) {
      _budgets[key] = MonthlyBudget(
        year: _selectedYear,
        month: _selectedMonth,
      ); //dla kazdego nieodwiedzonej daty(klucza) tworzymy nowy obiekt
    }
    return _budgets[key]!;
  }

  @override
  void initState() {
    super.initState();
    _loadBudgets(); // Wczytujemy zapisane dane przy uruchomieniu aplikacji
  }

  // Odczytuje zapisane budżety z pamięci telefonu
  Future<void> _loadBudgets() async {
    final prefs = await SharedPreferences.getInstance();
    final String? budgetsJson = prefs.getString('saved_budgets');

    if (budgetsJson == null) return;

    try {
      final Map<String, dynamic> decodedMap = jsonDecode(budgetsJson);
      final Map<String, MonthlyBudget> loadedBudgets = {};

      decodedMap.forEach((key, value) {
        loadedBudgets[key] = MonthlyBudget.fromJson(value);
      });

      if (!mounted) return;
      setState(() {
        _budgets
          ..clear()
          ..addAll(loadedBudgets);
      });
    } catch (e) {
      debugPrint('Błąd odczytu zapisanych budżetów: $e');
    }
  }

  // Zapisuje całą mapę _budgets do pamięci telefonu jako tekst JSON
  Future<void> _saveBudgets() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> encodedMap = {};
    _budgets.forEach((key, budget) {
      encodedMap[key] = budget.toJson();
    });
    await prefs.setString('saved_budgets', jsonEncode(encodedMap));
  }

  //Funkcja cofająca o miesiąc
  void _previousMonth() {
    setState(() {
      if (_selectedMonth == 1) {
        _selectedMonth = 12;
        _selectedYear--;
      } else {
        _selectedMonth--;
      }
    });
  }

  //Funkcja idąca o 1 misiąc do przodu
  void _nextMonth() {
    setState(() {
      if (_selectedMonth == 12) {
        _selectedMonth = 1;
        _selectedYear++;
      } else {
        _selectedMonth++;
      }
    });
  }

  //funkcja build rysuje tylko to co widać na ekranie
  @override
  Widget build(BuildContext context) {
    final budget = _currentBudget;
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.pageBackground,
        scrolledUnderElevation: 0,
        centerTitle: true, // Wymusza wyśrodkowanie na Androidzie i Windowsie (na iOS jest domyślne)
        title: ClipRRect(
          borderRadius: BorderRadius.circular(
            10,
          ), // Zaokrągla rogi kwadratowej grafiki
          child: Image.asset('assets/icon/app_icon.png', height: 36, width: 36),
        ),
      ),
      body: Column(
        children: [
          //pasek wyboru miesiąca
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: AppColors.monthBar,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //strzałka w lewo
              children: [
                IconButton(
                  onPressed: _previousMonth,
                  icon: const Icon(
                    Icons.chevron_left,
                    size: 32,
                    color: AppColors.appBarText,
                  ),
                ),
                //Nazwa miesiąca i rok
                Text(
                  '${_monthNames[_selectedMonth - 1]} $_selectedYear',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.appBarText,
                  ),
                ),
                //Strzalka w prawo
                IconButton(
                  onPressed: _nextMonth,
                  icon: const Icon(
                    Icons.chevron_right,
                    size: 32,
                    color: AppColors.appBarText,
                  ),
                ),
              ],
            ),
          ),
          //Reszta ekranu pod paskiem
          Expanded(
            child: !budget.isBudgetSet
                ? EmptyMonthCard(
                    monthName: _monthNames[_selectedMonth - 1],
                    year: _selectedYear,
                    onAddBudget: _showSetBudgetDialog,
                  )
                : _buildActiveMonthView(budget),
          ),
        ],
      ),
    );
  }

  //wykres + legenda
  Widget _buildActiveMonthView(MonthlyBudget budget) {
    //jaki % budzetu to wolne srodki
    final double percentage =
        (budget.initialBudget != null && budget.initialBudget! > 0)
        ? (budget.freeFunds / budget.initialBudget!) * 100
        : 0;

    //kolor na podstawie %
    Color fundsColor;
    if (percentage >= 50) {
      fundsColor = AppColors.freeFunds;
    } else if (percentage >= 30) {
      fundsColor = AppColors.midBudget;
    } else {
      fundsColor = AppColors.expense;
    }
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Budżet: ${budget.initialBudget!.toStringAsFixed(2)} PLN',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: AppColors.appBarText,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _showSetBudgetDialog,
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: AppColors.appBarText,
                  size: 26,
                ),
              ),
            ],
          ),
          //napis z calkowitym budzetem

          RichText(
            text: TextSpan(
              //podstawowy tekst i jego styl
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.subText,
              ),
              text: 'Dostępne środki: ',
              children: [
                TextSpan(
                  //osobny fragment textu ktory moze miec swoj wlasny styl
                  text: '${budget.freeFunds.toStringAsFixed(2)} PLN',
                  style: TextStyle(color: fundsColor),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          //Przełącznik wykresów
          SegmentedButton<int>(
            //Wyłączenie ikony ptaszka, dzięki czemu przycisk nie zmienia rozmiaru
            showSelectedIcon: false,

            style: ButtonStyle(
              // Tło przycisków w zależności od stanu
              backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                if (states.contains(WidgetState.selected)) {
                  // Zaznaczony: półprzezroczysta biel (efekt oszronionego szkła)
                  return Colors.white.withValues(alpha: 0.15);
                }
                // Niezaznaczony: całkowicie przezroczysty
                return Colors.transparent;
              }),
              // Kolor tekstu
              foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white; // Mocna biel dla wybranego
                }
                return Colors.white.withValues(
                  alpha: 0.5,
                ); // Przygaszona biel dla niewybranego
              }),
              // Delikatna, półprzezroczysta ramka wokół całego przełącznika
              side: WidgetStateProperty.all(
                BorderSide(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
            ),
            segments: const [
              ButtonSegment(
                value: 0,
                label: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Widok budżetu'),
                ),
              ),
              ButtonSegment(
                value: 1,
                label: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Widok transakcji'),
                ),
              ),
            ],
            selected: {_currentChartIndex},
            onSelectionChanged: (newSelection) {
              setState(() {
                _currentChartIndex = newSelection.first;
              });
            },
          ),
          const SizedBox(height: 32),

          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryButton,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: _showAddTransactionSheet,
            icon: const Icon(Icons.add, color: AppColors.appBarText),
            label: const Text(
              'Dodaj transakcję',
              style: TextStyle(color: AppColors.appBarText, fontSize: 16),
            ),
          ),
          const SizedBox(height: 32),

          //Wyswietlamy wykres w zaleznosci od przelacznika
          _currentChartIndex == 0
              ? MainBudgetChart(budget: budget)
              : SubCategoryChart(
                  budget: budget,
                  onCategorySelected: (category) =>
                      _showHistorySheet(budget, category: category),
                ),

          const SizedBox(height: 32),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppColors.subText),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _showLegendSheet(budget),
                  child: Text(
                    _currentChartIndex == 0
                        ? 'Kategorie budżetu'
                        : 'Kategorie transakcji',
                    style: TextStyle(color: AppColors.appBarText, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppColors.subText),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _showHistorySheet(budget),
                  child: const Text(
                    'Historia transakcji',
                    style: TextStyle(color: AppColors.appBarText, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //wywołanie okienka wpisania budzetu
  void _showSetBudgetDialog() {
    // Obliczamy sumę wydatków i inwestycji, by nie pozwolić ustawić mniejszego budżetu
    final totalSpends =
        _currentBudget.totalExpenses + _currentBudget.totalInvestments;

    //funkcja fluttera do pop-up na srodku ekranu
    showDialog(
      context: context,
      builder: (context) => SetBudgetDialog(
        monthName: _monthNames[_selectedMonth - 1],
        year: _selectedYear,
        initialBudget: _currentBudget.initialBudget,
        minRequiredBudget: totalSpends,
        // Odbieramy nową kwotę z okienka i odświeżamy ekran główny
        onSave: (amount) {
          setState(() {
            _currentBudget.initialBudget = amount;
          });
          _saveBudgets();
        },
      ),
    );
  }

  //funkcja wysuwajaca panel dodania transakcji z dolu ekranu
  void _showAddTransactionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, //panel moze zajac wiecej miejsca na ekranie (np przy wysunieciu klawiatury)
      backgroundColor: AppColors.pageBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ), //zaokraglone gorne rogi panelu
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context)
                .viewInsets
                .bottom, //podnosi zawartość panelu o wysokość klawiatury tel
            left: 24,
            right: 24,
            top: 24,
          ),
          child: AddTransactionForm(
            availableFunds: _currentBudget.freeFunds,
           onSave: (title, price, category) {
              final now = DateTime.now();
              final txDate =
                  (_selectedYear == now.year && _selectedMonth == now.month)
                      ? now
                      : DateTime(_selectedYear, _selectedMonth, 1);

              final newTx = BudgetTransaction(
                id: DateTime.now().toString(),
                title: title,
                price: price,
                subCategory: category,
                date: txDate,
              );
              setState(() {
                _currentBudget.transactions.add(newTx);
              });
              _saveBudgets();
              Navigator.pop(context);
            },
          ),
        );
      },
    );
  }

  // Panel wysuwany z legendą
  void _showLegendSheet(MonthlyBudget budget) {
    showModalBottomSheet(
      context: context,
      // Pozwala panelowi dopasować wysokość do zawartości (zamiast sztywnego limitu połowy ekranu)
      isScrollControlled: true,
      backgroundColor: AppColors.primaryButton,
      // Zaokrąglenie tylko górnych rogów wysuwanego panelu
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      // Zamiast budować UI tutaj, delegujemy je do osobnego widżetu BudgetLegendSheet
      builder: (context) => BudgetLegendSheet(
        budget: budget,
        // Przekazujemy aktywny tryb (0 - budżet, 1 - transakcje), by wyświetlić właściwą legendę
        chartIndex: _currentChartIndex,
      ),
    );
  }

  // Panel wysuwany z historią transakcji
  // Parametr {SubCategory? category} jest opcjonalny: null = cała historia, konkretna kategoria = filtrowanie
  void _showHistorySheet(MonthlyBudget budget, {SubCategory? category}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Pozwala panelowi zająć więcej miejsca
      backgroundColor: AppColors.primaryButton,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => TransactionsHistorySheet(
        budget: budget,
        filterCategory: category,
        // Funkcja zwrotna (callback): gdy usuniemy transakcję wewnątrz panelu,
        // ten pusty setState() zmusi ekran główny do odświeżenia wykresów i kwot
        onTransactionsChanged: () {
          setState(() {});
          _saveBudgets(); // Zapisujemy stan po usunięciu wpisów
        },
      ),
    );
  }
}
