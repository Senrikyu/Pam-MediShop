import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/mock_order_repository.dart';
import '../data/mock_product_repository.dart';
import '../widgets/info_row.dart';

/// Профиль пользователя. Выход — через диалог подтверждения.
/// С L4 здесь же переключатель аварии — единственное место UI, которому
/// позволено знать о mock-е (леса демонстрации, умирают на L5).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true; // эфемерное состояние — setState
  bool _simulateError = false; // эфемерное: живёт только на этом экране

  @override
  void initState() {
    super.initState();
    // экран мог пересоздаться — берём текущее положение аварии из mock-а
    _simulateError = context.read<MockProductRepository>().simulateError;
  }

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
    if (ok == true && context.mounted) {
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
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                'АР',
                style: textTheme.headlineMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Анна Руссу',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  InfoRow(label: 'E-mail', value: 'ana.rusu@mail.md'),
                  InfoRow(label: 'Телефон', value: '+373 69 123 456'),
                  InfoRow(
                    label: 'Любимая аптека',
                    value: 'Аптека №1 — ул. Штефан чел Маре, 12',
                  ),
                ],
              ),
            ),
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
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              value: _simulateError,
              secondary: const Icon(Icons.wifi_off),
              title: const Text('Симулировать сбой сети'),
              subtitle: const Text('Демонстрация экрана ошибки (L4)'),
              onChanged: (value) {
                setState(() => _simulateError = value);
                // read в callback-е: включаем аварию в обоих хранилищах
                context.read<MockProductRepository>().simulateError = value;
                context.read<MockOrderRepository>().simulateError = value;
              },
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
