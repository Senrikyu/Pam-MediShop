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

  // L5: поиск и ломти (пагинация) на сервере
  static const _limit = 20;
  String? _search;
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;

  bool get isLoading => _loading;
  String? get error => _error;
  List<Product> get products => List.unmodifiable(_products);
  bool get hasMore => _hasMore; // полная страница → видимо, есть ещё
  String? get search => _search;

  /// Первая страница. load() без аргументов (retry) сохраняет текущий фильтр.
  Future<void> load({String? search}) async {
    _search = search ?? _search;
    _page = 1;
    _loading = true;
    _error = null;
    notifyListeners(); // подписанные экраны входят в состояние «грузится»

    switch (await _repository.fetchAll(
        page: 1, limit: _limit, search: _search)) {
      case Ok(:final value):
        _products = value;
        _hasMore = value.length == _limit;
      case Err(:final msg):
        _error = msg;
    }
    _loading = false;
    notifyListeners(); // …и выходят: с товаром или с ошибкой — никогда молча
  }

  /// Следующая страница — приклеивается к списку (хвост ListView).
  Future<void> loadMore() async {
    if (_loadingMore || _loading || !_hasMore) return; // guard от дублей
    // БЕЗ notifyListeners: вызов идёт из itemBuilder, в разгар build
    _loadingMore = true;
    switch (await _repository.fetchAll(
        page: _page + 1, limit: _limit, search: _search)) {
      case Ok(:final value):
        _page += 1;
        _products = [..._products, ...value];
        _hasMore = value.length == _limit;
      case Err():
        _hasMore = false; // хвост тихо останавливается; retry — через load()
    }
    _loadingMore = false;
    notifyListeners();
  }

  /// Товар из загруженного списка; null — если его нет (или список ещё грузится).
  Product? byId(int id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }
}
