import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/constants.dart';
import '../data/product.dart';
import '../models/cart_model.dart';
import '../models/catalog_model.dart';
import '../widgets/error_view.dart';
import '../widgets/product_card.dart';

/// Каталог: три состояния (грузится / данные / ошибка с retry).
/// Выбранная категория и текст поиска — ЭФЕМЕРНОЕ состояние этого экрана
/// (setState), их больше никто не читает.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  int _category = 0; // 0 — «Все»
  String _query = '';

  List<Product> _filter(List<Product> all) {
    final q = _query.trim().toLowerCase();
    return all.where((p) {
      final byCategory = _category == 0 || p.category == categories[_category];
      final byQuery = q.isEmpty || p.name.toLowerCase().contains(q);
      return byCategory && byQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogModel>(); // watch в build

    final Widget list;
    if (model.isLoading) {
      list = const Center(child: CircularProgressIndicator()); // 1) грузится
    } else if (model.error != null) {
      list = ErrorView(
        message: model.error!, // 2) упало
        onRetry: () => context.read<CatalogModel>().load(), // read: действие
      );
    } else {
      final products = _filter(model.products); // 3) данные
      list = products.isEmpty
          ? const Center(child: Text('Ничего не найдено'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final product = products[index];
                return ProductCard(
                  key: ValueKey(product.id), // идентичность из данных
                  product: product,
                  // «зайду и вернусь» — push; id путешествует в адресе
                  onTap: () => context.push('/catalog/${product.id}'),
                );
              },
            );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Каталог'),
        actions: [
          IconButton(
            onPressed: () => context.go('/cart'), // другой раздел — go
            // один живой угол — Consumer: перестраивается только значок
            icon: Consumer<CartModel>(
              builder: (context, cart, child) => Badge(
                isLabelVisible: cart.count > 0,
                label: Text('${cart.count}'),
                child: child,
              ),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SearchBar(
              hintText: 'Поиск лекарств и товаров',
              leading: const Icon(Icons.search),
              onChanged: (value) => setState(() => _query = value),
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
                selected: index == _category,
                onSelected: (_) => setState(() => _category = index),
              ),
            ),
          ),
          Expanded(child: list),
        ],
      ),
    );
  }
}
