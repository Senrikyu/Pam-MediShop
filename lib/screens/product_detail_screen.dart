import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/format.dart';
import '../models/cart_model.dart';
import '../models/catalog_model.dart';
import '../widgets/category_style.dart';
import '../widgets/info_row.dart';

/// Карточка товара. Получает только id из адреса /catalog/:id
/// и сама находит свой товар — через модель каталога (источник ей не важен).
class ProductDetailScreen extends StatelessWidget {
  final int id;

  const ProductDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final model = context.watch<CatalogModel>();
    final product = model.byId(id);
    if (product == null) {
      // у null два смысла: список ещё грузится — или такого id нет
      return Scaffold(
        appBar: AppBar(title: const Text('Карточка товара')),
        body: Center(
          child: model.isLoading
              ? const CircularProgressIndicator()
              : const Text('Товар не существует'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Карточка товара')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Builder(builder: (context) {
            final style = CategoryStyle.of(product.category);
            return Container(
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [style.color.withValues(alpha: 0.7), style.color],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(style.icon, size: 96, color: Colors.white),
            );
          }),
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
                    // read в callback-е: действуем, а не следим
                    context.read<CartModel>().add(product);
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
