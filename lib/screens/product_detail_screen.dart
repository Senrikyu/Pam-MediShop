import 'package:flutter/material.dart';

import '../data/format.dart';
import '../data/mock_data.dart';
import '../widgets/info_row.dart';

/// Карточка товара. Получает только id из адреса /catalog/:id
/// и сама находит свой товар (на L4 — через Repository, на L5 — с сервера).
class ProductDetailScreen extends StatelessWidget {
  final int id;

  const ProductDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final found = mockProducts.where((p) => p.id == id).toList();
    if (found.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Карточка товара')),
        body: const Center(child: Text('Товар не найден')),
      );
    }
    final product = found.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Карточка товара')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.medication_outlined,
              size: 88,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(product.name, style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                formatPrice(product.price),
                style: textTheme.headlineSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Chip(
                avatar: Icon(
                  product.inStock ? Icons.check_circle : Icons.cancel,
                  size: 18,
                  color: product.inStock ? scheme.primary : scheme.error,
                ),
                label: Text(product.inStock ? 'В наличии' : 'Нет в наличии'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Описание', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(product.description, style: textTheme.bodyMedium),
                  const Divider(height: 24),
                  InfoRow(label: 'Категория', value: product.category),
                  const InfoRow(label: 'Отпуск', value: 'Без рецепта'),
                  const InfoRow(label: 'Получение', value: 'Самовывоз из аптеки'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            // Нет в наличии → кнопка недоступна (onPressed: null).
            onPressed: product.inStock
                ? () {
                    // Только объявляем — SnackBar. Корзина с памятью — L4.
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Добавлено в корзину: ${product.name}'),
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Добавить в корзину'),
          ),
        ],
      ),
    );
  }
}
