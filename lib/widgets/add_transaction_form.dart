import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../models/budget_models.dart';

class AddTransactionForm extends StatefulWidget {
  final double availableFunds;
  final Function(String, double, SubCategory)
  onSave; //funkcja ktora przekaze zebrane dane do glownego ekranu
  const AddTransactionForm({
    super.key,
    required this.availableFunds,
    required this.onSave,
  });

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm> {
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  SubCategory?
  _selectedCategory; //na poczatku kategoria nie jest wybrana wiec jest null
  String? _errorMessage;

  // Panel do wyboru kategorii z wyszukiwarką
  void _showCategoryPicker() {
    String searchQuery = ''; // Zmienna przechowująca wpisywany tekst

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Pozwala panelowi zająć więcej miejsca
      backgroundColor: AppColors.pageBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            // Filtrowanie kategorii na żywo (ignoruje wielkość liter)
            final filteredCategories = SubCategory.values.where((cat) {
              return cat.label.toLowerCase().contains(
                searchQuery.toLowerCase(),
              );
            }).toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              minChildSize: 0.5,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: 24,
                    right: 24,
                    top: 16,
                    bottom: MediaQuery.of(context).viewInsets.bottom, //zabezpieczenie by klawiatura nie zaslonila listy
                  ),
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

                      // Pole wyszukiwarki na samej górze
                      TextField(
                        autofocus: true, // Automatycznie otwiera klawiaturę
                        style: const TextStyle(color: AppColors.appBarText),
                        decoration: const InputDecoration(
                          hintText: 'Wyszukaj kategorię...',
                          hintStyle: TextStyle(color: AppColors.sub_text),
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.sub_text,
                          ),
                          border: OutlineInputBorder(),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.appBarText,
                              width: 1.5,
                            ),
                          ),
                        ),
                        onChanged: (value) {
                          setSheetState(() {
                            searchQuery = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Wygenerowana, przefiltrowana lista wyników
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: filteredCategories.length,
                          itemBuilder: (context, index) {
                            final category = filteredCategories[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: category.color,
                                radius: 8,
                              ),
                              title: Text(
                                category.label,
                                style: const TextStyle(
                                  color: AppColors.appBarText,
                                ),
                              ),
                              onTap: () {
                                // Główny setState formularza, by zapisać wybór
                                setState(() {
                                  _selectedCategory = category;
                                });
                                Navigator.pop(context); // Zamknięcie panelu
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _submitData() {
    final title = _titleController.text;
    final priceText = _priceController.text.replaceAll(',', '.');
    final price = double.tryParse(priceText);

    setState(() {
      _errorMessage = null;
    });

    if (title.isEmpty ||
        price == null ||
        price <= 0 ||
        _selectedCategory == null) {
      return;
    }

    if (price > widget.availableFunds) {
      setState(() {
        _errorMessage = 'Brak wolnych środków na koncie';
      });
      return;
    }
    //jesli wszystko jest poprawnie wysyłamy dane w góre(do HomeScreen)
    widget.onSave(title, price, _selectedCategory!);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          CrossAxisAlignment.stretch, //rozciaga przycisk na cala szerokosc
      children: [
        //maly szary uchwyt
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Nowa Transakcja',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.appBarText,
          ),
        ),
        const SizedBox(height: 24),

        //pole nazwy transakcji
        TextField(
          controller: _titleController,
          style: const TextStyle(color: AppColors.appBarText),
          decoration: const InputDecoration(
            labelText: 'Krótki opis transakcji',
            labelStyle: TextStyle(color: AppColors.sub_text),
            floatingLabelStyle: TextStyle(color: AppColors.appBarText),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.appBarText, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 16),

        //Pole kwoty
        TextField(
          controller: _priceController,
          style: const TextStyle(color: AppColors.appBarText),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Kwota (zł)',
            labelStyle: TextStyle(color: AppColors.sub_text),
            floatingLabelStyle: TextStyle(color: AppColors.appBarText),
            border: OutlineInputBorder(),
            suffixText: 'PLN',
            suffixStyle: TextStyle(color: AppColors.appBarText),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.appBarText, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Rozwijana lista z podkategoriami
        InkWell(
          onTap: _showCategoryPicker,
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Wybierz kategorię transakcji',
              labelStyle: TextStyle(color: AppColors.sub_text),
              floatingLabelStyle: TextStyle(color: AppColors.appBarText),
              border: OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Jeśli nic nie wybrano, pokaż tekst zastępczy. Jeśli wybrano - pokaż kolor i nazwę.
                if (_selectedCategory == null)
                  const Text(
                    'Kliknij, by wyszukać...',
                    style: TextStyle(color: AppColors.sub_text),
                  )
                else
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _selectedCategory!.color,
                        radius: 8,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _selectedCategory!.label,
                        style: const TextStyle(color: AppColors.appBarText),
                      ),
                    ],
                  ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.sub_text,
                  size: 16,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        //komunikat błędu
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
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

        //przycisk zapisu
        FilledButton(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: AppColors.monthBar,
          ),
          onPressed: _submitData,
          child: const Text(
            'Dodaj transakcję',
            style: TextStyle(fontSize: 16, color: AppColors.appBarText),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
