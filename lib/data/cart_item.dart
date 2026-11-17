import 'product.dart';

/// Позиция корзины: товар + количество. Неизменяемая — новое количество
/// значит новую позицию (так модель всегда извещает об изменении).
class CartItem {
  final Product product;
  final int qty;

  const CartItem(this.product, this.qty);

  double get total => product.price * qty;
}
