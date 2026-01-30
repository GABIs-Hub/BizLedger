import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/products/screens/products_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BizLedger',
      theme: AppTheme.lightTheme,  // Using our custom theme
      debugShowCheckedModeBanner: false,
      home: const ProductsScreen(),
    );
  }
}