import 'package:flutter/material.dart';

import '../data/format.dart';
import '../data/mock_data.dart';
import '../widgets/info_row.dart';

/// Оформление заказа: аптека самовывоза + контактный телефон.
/// На L2 — макет формы без валидации и без сохранения.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = mockCart.fold<double>(0, (sum, item) => sum + item.total);
    final count = mockCart.fold<int>(0, (sum, item) => sum + item.qty);

    return Scaffold(
      appBar: AppBar(title: const Text('Оформление заказа')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Самовывоз', style: textTheme.titleMedium),
          const SizedBox(height: 12),
          DropdownMenu<String>(
            initialSelection: pharmacies.first,
            label: const Text('Аптека самовывоза'),
            expandedInsets: EdgeInsets.zero,
            dropdownMenuEntries: [
              for (final pharmacy in pharmacies)
                DropdownMenuEntry(value: pharmacy, label: pharmacy),
            ],
          ),
          const SizedBox(height: 16),
          const TextField(
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Контактный телефон',
              prefixText: '+373 ',
              prefixIcon: Icon(Icons.phone_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const TextField(
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Комментарий к заказу (необязательно)',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ваш заказ', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  InfoRow(label: 'Товаров', value: '$count шт.'),
                  const InfoRow(
                    label: 'Оплата',
                    value: 'В аптеке при получении',
                  ),
                  const Divider(height: 24),
                  InfoRow(label: 'Итого', value: formatPrice(total)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {},
            child: const Text('Подтвердить заказ'),
          ),
        ],
      ),
    );
  }
}
