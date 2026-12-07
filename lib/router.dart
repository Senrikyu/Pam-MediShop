import 'package:go_router/go_router.dart';

import 'screens/admin_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/login_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/profile_screen.dart';
import 'widgets/app_shell.dart';

/// Карта маршрутов приложения. Все экраны ТЗ получают адрес.
/// Адреса читаются как маленький REST API:
///   /login                 вход (вне вкладок)
///   /catalog               каталог
///   /catalog/:id           карточка товара
///   /cart                  корзина
///   /cart/checkout         оформление заказа
///   /orders                история заказов
///   /profile               профиль
///   /profile/admin         админ-панель (L6, только для админа)
///
/// С L5 стартовый адрес решает token (вошёл → каталог, нет → вход), а token
/// читается асинхронно — поэтому router создаёт main() через createRouter.
late final GoRouter router;

GoRouter createRouter({required String initialLocation}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/login', // ВНЕ shell-а: у входа нет нижней панели
      builder: (context, state) => const LoginScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/catalog',
              builder: (context, state) => const CatalogScreen(),
              routes: [
                GoRoute(
                  path: ':id', // полный адрес: /catalog/7
                  builder: (context, state) {
                    // параметр пути — всегда String, конвертация наша
                    final id = int.tryParse(state.pathParameters['id'] ?? '');
                    return ProductDetailScreen(id: id ?? -1);
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/cart',
              builder: (context, state) => const CartScreen(),
              routes: [
                GoRoute(
                  path: 'checkout', // полный адрес: /cart/checkout
                  builder: (context, state) => const CheckoutScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/orders',
              builder: (context, state) => const OrdersScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
              routes: [
                // L6: админ-панель — push из профиля
                GoRoute(
                  path: 'admin',
                  builder: (context, state) => const AdminScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
