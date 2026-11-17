import 'order.dart';
import 'result.dart';

/// Контракт хранилища заказов — вторая пишущая сущность MediShop,
/// тот же шаблон, что и ProductRepository.
abstract class OrderRepository {
  Future<Result<List<Order>>> fetchAll(
      {int page = 1, int limit = 20, String? search}); // GET /orders
  Future<Result<Order>> fetchById(int id); // GET    /orders/{id}
  Future<Result<Order>> create(Order order); // POST   /orders
  Future<Result<Order>> update(Order order); // PUT    /orders/{id}
  Future<Result<void>> delete(int id); // DELETE /orders/{id}
}
