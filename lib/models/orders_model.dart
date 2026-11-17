// models/orders_model.dart — история заказов: триада + мутации через хранилище.
import 'package:flutter/foundation.dart';

import '../data/order.dart';
import '../data/order_repository.dart';
import '../data/result.dart';

class OrdersModel extends ChangeNotifier {
  OrdersModel(this._repository); // DI через конструктор

  final OrderRepository _repository; // интерфейс, а не mock

  bool _loading = false;
  String? _error;
  List<Order> _orders = const [];

  bool get isLoading => _loading;
  String? get error => _error;
  List<Order> get orders => List.unmodifiable(_orders);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    switch (await _repository.fetchAll()) {
      case Ok(:final value):
        _orders = value;
      case Err(:final msg):
        _error = msg;
    }
    _loading = false;
    notifyListeners();
  }

  // Мутации. Конвенция как у validator: null — успех, строка — текст ошибки.

  /// Оформить заказ: id даёт хранилище, список узнают все подписчики.
  Future<String?> add(Order draft) async {
    switch (await _repository.create(draft)) {
      case Ok(:final value):
        _orders = [value, ..._orders]; // с id-ом от хранилища, первым в списке
        notifyListeners();
        return null;
      case Err(:final msg):
        return msg; // состояние нетронуто — экран решает, что показать
    }
  }

  /// Удалить заказ из истории.
  Future<String?> remove(int id) async {
    switch (await _repository.delete(id)) {
      case Ok():
        _orders = _orders.where((o) => o.id != id).toList();
        notifyListeners();
        return null;
      case Err(:final msg):
        return msg;
    }
  }
}
