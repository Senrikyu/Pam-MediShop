import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/cart_model.dart';

/// Оболочка с постоянными вкладками. Каждая вкладка хранит собственный
/// стек и состояние (прокрутка остаётся на месте при переключении).
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell, // содержимое текущей вкладки
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // повторный тап по активной вкладке возвращает в её корень
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication),
            label: 'Каталог',
          ),
          NavigationDestination(
            // значок с количеством: Consumer перестраивает только его
            icon: Consumer<CartModel>(
              builder: (context, cart, child) => Badge(
                isLabelVisible: cart.count > 0,
                label: Text('${cart.count}'),
                child: child,
              ),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_cart),
            label: 'Корзина',
          ),
          const NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Заказы',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}
