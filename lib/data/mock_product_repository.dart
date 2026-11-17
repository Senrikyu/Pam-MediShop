import 'mock_data.dart';
import 'product.dart';
import 'product_repository.dart';
import 'result.dart';

/// Хранилище товаров в памяти — «с повадками сети»: задержка + авария.
class MockProductRepository implements ProductRepository {
  final List<Product> _products = List.of(mockProducts); // seed из L2
  int _nextId = 1000; // выше любого id из seed-а
  bool simulateError = false; // авария: включена → любой вызов проваливается

  static const _latency = Duration(milliseconds: 800);
  static const _errNetwork = 'Сервер не отвечает — повторите попытку';
  static const _errNotFound = 'Товар не существует';

  /// Общий пролог каждого метода: сеть не отвечает мгновенно, а иногда падает.
  Future<String?> _network() async {
    await Future.delayed(_latency);
    return simulateError ? _errNetwork : null;
  }

  @override
  Future<Result<List<Product>>> fetchAll() async {
    final error = await _network();
    if (error != null) return Err(error);
    return Ok(List.of(_products)); // копия — внутренность не отдаётся из рук
  }

  @override
  Future<Result<Product>> fetchById(int id) async {
    final error = await _network();
    if (error != null) return Err(error);
    final index = _products.indexWhere((p) => p.id == id);
    if (index == -1) return const Err(_errNotFound); // «404» mock-а
    return Ok(_products[index]);
  }

  @override
  Future<Result<Product>> create(Product product) async {
    final error = await _network();
    if (error != null) return Err(error);
    final created = product.copyWith(id: _nextId++); // id даёт ХРАНИЛИЩЕ
    _products.add(created);
    return Ok(created);
  }

  @override
  Future<Result<Product>> update(Product product) async {
    final error = await _network();
    if (error != null) return Err(error);
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) return const Err(_errNotFound);
    _products[index] = product;
    return Ok(product);
  }

  @override
  Future<Result<void>> delete(int id) async {
    final error = await _network();
    if (error != null) return Err(error);
    final before = _products.length;
    _products.removeWhere((p) => p.id == id);
    if (_products.length == before) return const Err(_errNotFound);
    return const Ok(null); // «удалил, отдать нечего» — как 204 на L5
  }
}
