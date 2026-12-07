import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/format.dart';
import '../data/order.dart';
import '../models/orders_model.dart';
import '../widgets/error_view.dart';
import '../widgets/status_badge.dart';

/// История заказов: три состояния + удаление заказа с подтверждением.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  /// Деструктивное действие: диалог из L3 получает настоящий эффект.
  /// true — заказ удалён (его больше нет нигде), false — отказ или ошибка.
  Future<bool> _confirmDelete(BuildContext context, Order order) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Удалить заказ №${order.id}?'),
        content: const Text('Заказ исчезнет из истории.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Нет'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return false;

    final error = await context.read<OrdersModel>().remove(order.id);
    if (!context.mounted) return false; // экран мог умереть, пока «запрос» летел
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return false;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Заказ №${order.id} удалён')),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<OrdersModel>(); // watch в build

    final Widget body;
    if (model.isLoading) {
      body = const Center(child: CircularProgressIndicator()); // 1) грузится
    } else if (model.error != null) {
      body = ErrorView(
        message: model.error!, // 2) упало
        onRetry: () => context.read<OrdersModel>().load(),
      );
    } else if (model.orders.isEmpty) {
      body = const Center(child: Text('Заказов пока нет'));
    } else {
      final orders = model.orders; // 3) данные
      // L6: потянуть вниз — обновить (видно, как админ меняет статус)
      body = RefreshIndicator(
        onRefresh: () => context.read<OrdersModel>().load(),
        child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final order = orders[index];
          return Dismissible(
            key: ValueKey(order.id), // идентичность из данных, не UniqueKey
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              color: Theme.of(context).colorScheme.errorContainer,
              child: const Icon(Icons.delete_outline),
            ),
            // удаляем ДО анимации: при ошибке карточка возвращается на место
            confirmDismiss: (_) => _confirmDelete(context, order),
            child: _OrderCard(
              order: order,
              onDelete: () => _confirmDelete(context, order),
            ),
          );
        },
      ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('История заказов'),
        actions: [
          IconButton(
            tooltip: 'Обновить',
            onPressed: () => context.read<OrdersModel>().load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onDelete;

  const _OrderCard({required this.order, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Заказ №${order.id}',
                    style: textTheme.titleMedium,
                  ),
                ),
                StatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              order.date,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(order.itemsSummary, style: textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              order.pharmacy,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatPrice(order.total),
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Удалить заказ',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
