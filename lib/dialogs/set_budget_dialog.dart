import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// Okienko (AlertDialog) do wpisywania lub edycji miesięcznego budżetu
class SetBudgetDialog extends StatefulWidget {
  final String monthName;
  final int year;
  final double? initialBudget;
  // Minimalna kwota wynikająca z już dodanych wydatków i inwestycji
  final double minRequiredBudget;
  // Przekazuje poprawną kwotę z powrotem do ekranu głównego
  final Function(double) onSave;

  const SetBudgetDialog({
    super.key,
    required this.monthName,
    required this.year,
    required this.initialBudget,
    required this.minRequiredBudget,
    required this.onSave,
  });

  @override
  State<SetBudgetDialog> createState() => _SetBudgetDialogState();
}

class _SetBudgetDialogState extends State<SetBudgetDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // jesli budzet jest wpisany pokaz go w polu w przeciwnym razie pole bedzie puste (nasza kwota bedzie zawsze miala 2 miejsca po przecinku)
    _controller = TextEditingController(
      text: widget.initialBudget?.toStringAsFixed(2) ?? '',
    );
  }

  @override
  void dispose() {
    // Sprzątamy kontroler z pamięci po zamknięciu okienka
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.monthBar,
      title: Text(
        'Budżet na ${widget.monthName} ${widget.year}',
        style: const TextStyle(color: Colors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            style: const TextStyle(color: AppColors.appBarText),
            controller: _controller, //podpiecie kontrolera
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ), //otworzy sie typ klawiatury z cyframi ulatwiajac wpisywanie kwot
            autofocus: true, //od razu po otwarciu okna wysun klawiature
            decoration: const InputDecoration(
              labelText: 'Wielkość budżetu',
              labelStyle: TextStyle(color: AppColors.sub_text),
              floatingLabelStyle: TextStyle(color: Colors.white),
              border: OutlineInputBorder(),
              suffixText: 'PLN', //staly dopisek na koncu pola
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.appBarText, width: 1.5),
              ),
            ),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.expense,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(backgroundColor: AppColors.primaryButton),
          onPressed: () => Navigator.pop(context), //zamykamy okno
          child: const Text(
            'Anuluj',
            style: TextStyle(color: AppColors.appBarText),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primaryButton,
          ),
          //co sie dzieje po kliknięciu zapisz
          onPressed: () {
            final input = _controller.text.replaceAll(
              ',',
              '.',
            ); //podmienia przecinek na programistyczna kropke by uniknac bledów
            final amount = double.tryParse(input); //zamieniamy tekst na liczbe double(jesli ktos wpisze np 'abc' to null wiec apka nie pozwoli go zapisac)

            if (amount != null && amount > 0) {
              if (amount < widget.minRequiredBudget) {
                setState(() {
                  _errorMessage =
                      'Budżet musi wynosić minimum ${widget.minRequiredBudget.toStringAsFixed(2)} PLN';
                });
                return;
              }

              widget.onSave(amount);
              Navigator.pop(context);
            }
          },
          child: const Text('Zapisz'),
        ),
      ],
    );
  }
}
