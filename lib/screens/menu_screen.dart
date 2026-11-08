import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'checkout_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';

/// Строительные леса L2: стартовый экран с кнопкой на каждый экран.
/// На L3 заменяется настоящей навигацией (go_router) и удаляется.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final items = <(String, IconData, Widget)>[
      ('Вход / регистрация', Icons.login, const LoginScreen()),
      ('Каталог товаров', Icons.search, const CatalogScreen()),
      (
        'Карточка товара',
        Icons.medication_outlined,
        ProductDetailScreen(product: mockProducts.first),
      ),
      ('Корзина', Icons.shopping_cart_outlined, const CartScreen()),
      ('Оформление заказа', Icons.assignment_outlined, const CheckoutScreen()),
      ('История заказов', Icons.history, const OrdersScreen()),
      ('Профиль', Icons.person_outline, const ProfileScreen()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('MediShop — экраны')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final (title, icon, screen) = items[index];
          return Card(
            child: ListTile(
              leading: Icon(icon),
              title: Text(title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(context, screen),
            ),
          );
        },
      ),
    );
  }
}
