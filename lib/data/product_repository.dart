import 'product.dart';
import 'result.dart';

/// Контракт хранилища товаров: ЧТО можно попросить, а не КАК.
/// Сегодня (L4) его реализует MockProductRepository, на L5 — http-вариант;
/// экраны и модели знают только этот интерфейс.
abstract class ProductRepository {
  Future<Result<List<Product>>> fetchAll(); // L5: GET    /products
  Future<Result<Product>> fetchById(int id); // L5: GET    /products/{id}
  Future<Result<Product>> create(Product product); // L5: POST   /products
  Future<Result<Product>> update(Product product); // L5: PUT    /products/{id}
  Future<Result<void>> delete(int id); // L5: DELETE /products/{id}
}
