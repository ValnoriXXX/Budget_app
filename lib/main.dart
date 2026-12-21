import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_colors.dart';

void main() {
  runApp(const BudgetApp());
}

class BudgetApp extends StatelessWidget {
  const BudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Budżet Domowy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.appBarText,
          onPrimary: Colors.black,
          surface: AppColors.monthBar,
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColors.appBarText,
          selectionColor: AppColors.appBarText.withValues(alpha: 0.3),
          selectionHandleColor: AppColors.appBarText,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
