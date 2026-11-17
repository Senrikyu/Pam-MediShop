import 'product.dart';
import 'result.dart';

/// Контракт хранилища товаров: ЧТО можно попросить, а не КАК.
/// L4: реализовывал MockProductRepository; L5: HttpProductRepository.
/// Экраны и модели знают только этот интерфейс.
abstract class ProductRepository {
  // L5: интерфейс растёт совместимо — опциональные именованные параметры,
  // старый вызов fetchAll() компилируется без изменений.
  Future<Result<List<Product>>> fetchAll(
      {int page = 1, int limit = 20, String? search}); // GET /products
  Future<Result<Product>> fetchById(int id); // GET    /products/{id}
  Future<Result<Product>> create(Product product); // POST   /products
  Future<Result<Product>> update(Product product); // PUT    /products/{id}
  Future<Result<void>> delete(int id); // DELETE /products/{id}
}
