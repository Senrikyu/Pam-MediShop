// models/catalog_model.dart — состояние каталога + триада loading/data/error (C8).
import 'package:flutter/foundation.dart';

import '../data/product.dart';
import '../data/product_repository.dart';
import '../data/result.dart';

class CatalogModel extends ChangeNotifier {
  CatalogModel(this._repository); // простой DI: хранилище — в конструкторе

  final ProductRepository _repository; // тип — ИНТЕРФЕЙС, а не mock!

  bool _loading = false;
  String? _error;
  List<Product> _products = const [];

  bool get isLoading => _loading;
  String? get error => _error;
  List<Product> get products => List.unmodifiable(_products);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners(); // подписанные экраны входят в состояние «грузится»

    switch (await _repository.fetchAll()) {
      case Ok(:final value):
        _products = value;
      case Err(:final msg):
        _error = msg;
    }
    _loading = false;
    notifyListeners(); // …и выходят: с товаром или с ошибкой — никогда молча
  }

  /// Товар из загруженного списка; null — если его нет (или список ещё грузится).
  Product? byId(int id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }
}
