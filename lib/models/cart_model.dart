// models/cart_model.dart — разделяемое состояние: чистый Dart, без widget-ов.
// Корзину читают несколько экранов (каталог, карточка, корзина, оформление,
// значок на вкладке) — поэтому она в модели, а не в setState одного экрана.
import 'package:flutter/foundation.dart'; // ChangeNotifier — это не widget

import '../data/cart_item.dart';
import '../data/product.dart';

class CartModel extends ChangeNotifier {
  // id товара → позиция. Коллекция ПРИВАТНА: менять её можно только через
  // методы ниже, а каждый из них заканчивается notifyListeners().
  final Map<int, CartItem> _items = {};

  /// Наружу — только копия для чтения: cart.items.add(...) невозможен.
  List<CartItem> get items => List.unmodifiable(_items.values);

  /// Сколько штук всего (для значка корзины).
  int get count => _items.values.fold(0, (sum, item) => sum + item.qty);

  double get total => _items.values.fold(0.0, (sum, item) => sum + item.total);

  bool get isEmpty => _items.isEmpty;

  /// Состав для заказа: «Парацетамол 500 мг, 10 таблеток ×2, ...».
  String get summary =>
      _items.values.map((i) => '${i.product.name} ×${i.qty}').join(', ');

  void add(Product product) {
    final current = _items[product.id];
    _items[product.id] = CartItem(product, (current?.qty ?? 0) + 1);
    notifyListeners(); // весть уходит ко ВСЕМ подписчикам
  }

  /// Минус одна штука; последняя штука убирает позицию.
  void decrement(int productId) {
    final current = _items[productId];
    if (current == null) return;
    if (current.qty <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = CartItem(current.product, current.qty - 1);
    }
    notifyListeners();
  }

  void remove(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
