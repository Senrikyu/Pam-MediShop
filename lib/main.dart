import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/mock_order_repository.dart';
import 'data/mock_product_repository.dart';
import 'models/cart_model.dart';
import 'models/catalog_model.dart';
import 'models/orders_model.dart';
import 'router.dart';

// main.dart — корень композиции: ЗДЕСЬ (и только здесь) выбирается источник
// данных. На L5 вместо mock-ов сюда встанут http-варианты — и всё.
void main() {
  final products = MockProductRepository();
  final orders = MockOrderRepository();

  runApp(
    MultiProvider(
      providers: [
        // леса демонстрации аварии (переключатель в профиле) — исчезнут на L5
        Provider<MockProductRepository>.value(value: products),
        Provider<MockOrderRepository>.value(value: orders),
        // модели — фабрикой: Provider создаёт лениво и сам вызывает dispose
        ChangeNotifierProvider(
          create: (_) => CatalogModel(products)..load(), // DI + первая загрузка
        ),
        ChangeNotifierProvider(
          create: (_) => OrdersModel(orders)..load(),
        ),
        ChangeNotifierProvider(create: (_) => CartModel()),
      ],
      child: const MediShopApp(), // MaterialApp.router — нетронут с L3
    ),
  );
}

class MediShopApp extends StatelessWidget {
  const MediShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp.router: навигацию принимает router, параметра home нет.
    return MaterialApp.router(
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
      routerConfig: router,
    );
  }
}
