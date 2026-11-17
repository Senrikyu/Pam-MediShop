import 'order.dart';
import 'result.dart';

/// Контракт хранилища заказов — вторая пишущая сущность MediShop,
/// тот же шаблон, что и ProductRepository.
abstract class OrderRepository {
  Future<Result<List<Order>>> fetchAll(); // L5: GET    /orders
  Future<Result<Order>> fetchById(int id); // L5: GET    /orders/{id}
  Future<Result<Order>> create(Order order); // L5: POST   /orders
  Future<Result<Order>> update(Order order); // L5: PUT    /orders/{id}
  Future<Result<void>> delete(int id); // L5: DELETE /orders/{id}
}
