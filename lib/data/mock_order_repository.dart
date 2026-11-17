import 'mock_data.dart';
import 'order.dart';
import 'order_repository.dart';
import 'result.dart';

/// Хранилище заказов в памяти — «с повадками сети»: задержка + авария.
class MockOrderRepository implements OrderRepository {
  final List<Order> _orders = List.of(mockOrders); // seed из L2
  int _nextId = 1043; // выше любого id из seed-а
  bool simulateError = false; // авария: включена → любой вызов проваливается

  static const _latency = Duration(milliseconds: 800);
  static const _errNetwork = 'Сервер не отвечает — повторите попытку';
  static const _errNotFound = 'Заказ не существует';

  /// Общий пролог каждого метода: сеть не отвечает мгновенно, а иногда падает.
  Future<String?> _network() async {
    await Future.delayed(_latency);
    return simulateError ? _errNetwork : null;
  }

  @override
  Future<Result<List<Order>>> fetchAll() async {
    final error = await _network();
    if (error != null) return Err(error);
    return Ok(List.of(_orders)); // копия — внутренность не отдаётся из рук
  }

  @override
  Future<Result<Order>> fetchById(int id) async {
    final error = await _network();
    if (error != null) return Err(error);
    final index = _orders.indexWhere((o) => o.id == id);
    if (index == -1) return const Err(_errNotFound); // «404» mock-а
    return Ok(_orders[index]);
  }

  @override
  Future<Result<Order>> create(Order order) async {
    final error = await _network();
    if (error != null) return Err(error);
    final created = order.copyWith(id: _nextId++); // id даёт ХРАНИЛИЩЕ
    _orders.insert(0, created); // новый заказ — первым в истории
    return Ok(created);
  }

  @override
  Future<Result<Order>> update(Order order) async {
    final error = await _network();
    if (error != null) return Err(error);
    final index = _orders.indexWhere((o) => o.id == order.id);
    if (index == -1) return const Err(_errNotFound);
    _orders[index] = order;
    return Ok(order);
  }

  @override
  Future<Result<void>> delete(int id) async {
    final error = await _network();
    if (error != null) return Err(error);
    final before = _orders.length;
    _orders.removeWhere((o) => o.id == id);
    if (_orders.length == before) return const Err(_errNotFound);
    return const Ok(null); // «удалил, отдать нечего» — как 204 на L5
  }
}
