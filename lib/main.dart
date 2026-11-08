import 'package:flutter/material.dart';

void main() => runApp(const MediShopApp());

class MediShopApp extends StatelessWidget {
  const MediShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediShop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Медицинский синий: вся палитра выводится из одного seed-цвета.
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      home: Scaffold(appBar: AppBar(title: const Text('MediShop'))),
    );
  }
}
