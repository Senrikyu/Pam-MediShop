import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/auth_api.dart';
import '../data/result.dart';
import '../models/cart_model.dart';
import '../widgets/info_row.dart';

/// Профиль пользователя. Выход — через диалог подтверждения.
/// L5: переключатель аварии умер вместе с mock-ом — ошибку теперь
/// провоцируют честно, остановкой сервера. Выход стирает token.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true; // эфемерное состояние — setState
  // L5: имя и e-mail — с сервера (GET /me), а не зашитые в код
  late final Future<Result<({String name, String email, bool isAdmin})>> _me;

  @override
  void initState() {
    super.initState();
    _me = context.read<AuthApi>().me(); // read в initState — один запрос
  }

  static String _initials(String name) => name
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();

  Future<void> _logout(BuildContext context) async {
    // Просим решение — диалог с await и результатом (true / false / null).
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Выйти из аккаунта?'),
        content: const Text('Чтобы заказывать, нужно будет войти снова.'),
        actions: [
          TextButton(
            // закрываем именно диалог (dialogCtx), а не экран
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Нет'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Да, выйти'),
          ),
        ],
      ),
    );
    // диалог, закрытый мимо, даёт null — поэтому ok == true, а не ok!
    if (ok != true || !context.mounted) return;
    context.read<CartModel>().clear(); // корзина — не для следующего пользователя
    await context.read<AuthApi>().logout(); // token стёрт из prefs
    if (context.mounted) {
      context.go('/login'); // go: раздел с вкладками уходит из стека
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FutureBuilder(
            future: _me,
            builder: (context, snapshot) {
              final result = snapshot.data;
              final (String name, String email) = switch (result) {
                Ok(:final value) => (value.name, value.email),
                Err(:final msg) => ('—', msg),
                null => ('…', 'загружается'),
              };
              return Column(
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 44,
                      backgroundColor: scheme.primaryContainer,
                      child: Text(
                        result is Ok ? _initials(name) : '?',
                        style: textTheme.headlineMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          InfoRow(label: 'E-mail', value: email),
                          const InfoRow(
                            label: 'Оплата',
                            value: 'В аптеке при получении',
                          ),
                        ],
                      ),
                    ),
                  ),
                  // L6: вход в админ-панель видит только админ (роль с сервера)
                  if (result case Ok(:final value) when value.isAdmin) ...[
                    const SizedBox(height: 8),
                    Card(
                      color: scheme.tertiaryContainer,
                      child: ListTile(
                        leading: Icon(Icons.admin_panel_settings,
                            color: scheme.onTertiaryContainer),
                        title: const Text('Админ-панель'),
                        subtitle:
                            const Text('Заказы, товары и статистика аптеки'),
                        trailing: const Icon(Icons.chevron_right),
                        // «зайду и вернусь» — push
                        onTap: () => context.push('/profile/admin'),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              value: _notifications,
              onChanged: (value) => setState(() => _notifications = value),
              title: const Text('Уведомления о заказах'),
              subtitle: const Text('Сообщим, когда заказ будет готов'),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Выйти из аккаунта'),
          ),
        ],
      ),
    );
  }
}
