import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/admin_api.dart';
import 'data/api_config.dart';
import 'data/auth_api.dart';
import 'data/http_order_repository.dart';
import 'data/http_product_repository.dart';
import 'data/product_repository.dart';
import 'data/token_store.dart';
import 'models/cart_model.dart';
import 'models/catalog_model.dart';
import 'models/orders_model.dart';
import 'router.dart';

// main.dart — корень композиции: ЗДЕСЬ (и только здесь) меняется источник.
// L4: Mock*Repository → L5: Http*Repository. Экраны и модели не тронуты.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // prefs до runApp (C9)
  final tokens = TokenStore();
  final loggedIn = await tokens.read() != null; // запуск решает по token-у

  router = createRouter(initialLocation: loggedIn ? '/catalog' : '/login');

  // 401 → login, в одном месте: repository не знает о router-е
  void toLogin() => router.go('/login');
  final products =
      HttpProductRepository(apiBase, tokens, onUnauthorized: toLogin);
  final orders = HttpOrderRepository(apiBase, tokens, onUnauthorized: toLogin);

  runApp(
    MultiProvider(
      providers: [
        Provider<AuthApi>(create: (_) => AuthApi(apiBase, tokens)),
        // L6: админ-панель — свой API и тот же репозиторий товаров (CRUD)
        Provider<AdminApi>(create: (_) => AdminApi(apiBase, tokens)),
        Provider<ProductRepository>.value(value: products),
        ChangeNotifierProvider(
          create: (_) => CatalogModel(products)..load(), // DI — как на L4
        ),
        ChangeNotifierProvider(
          create: (_) => OrdersModel(orders)..load(),
        ),
        ChangeNotifierProvider(create: (_) => CartModel()), // нетронута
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
          secondary: const Color(0xFF00ACC1), // бирюзовый акцент
        ),
        // светло-голубой фон: белые карточки на нём «светятся»
        scaffoldBackgroundColor: const Color(0xFFF3F7FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF3F7FC),
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0D47A1),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: Color(0xFFB3E5FC),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      routerConfig: router,
    );
  }
}
