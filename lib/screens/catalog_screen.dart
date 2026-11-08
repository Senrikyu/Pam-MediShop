import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../widgets/product_card.dart';

/// Каталог: поиск + фильтр по категории (визуально; работать начнут на L4).
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Каталог'),
        actions: [
          IconButton(
            // переход между разделами (вкладками) — go
            onPressed: () => context.go('/cart'),
            icon: Badge(
              label: Text('${mockCart.length}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SearchBar(
              hintText: 'Поиск лекарств и товаров',
              leading: Icon(Icons.search),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) => ChoiceChip(
                label: Text(categories[index]),
                selected: index == 0,
                onSelected: (_) {},
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: mockProducts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final product = mockProducts[index];
                return ProductCard(
                  product: product,
                  // «зайду и вернусь» — push; id путешествует в адресе
                  onTap: () => context.push('/catalog/${product.id}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
