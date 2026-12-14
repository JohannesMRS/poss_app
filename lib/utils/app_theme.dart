import 'package:flutter/material.dart';


class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        // Size(0, 48): tinggi minimal 48, TANPA memaksa lebar tak hingga.
        // (Size.fromHeight(48) = lebar infinity → error "infinite width" di dalam Row,
        //  mis. tombol Bayar pada bar total TransactionScreen.)
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
