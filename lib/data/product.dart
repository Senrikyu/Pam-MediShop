/// Товар аптеки — доменная модель. Вынесена из mock_data.dart на L4:
/// mock умрёт на L5, а сущность переживёт его (на L5 добавятся fromJson/toJson).
class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final String category;
  final bool inStock;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.inStock = true,
  });

  /// Граница JSON (L5): язык сервера → доменная модель.
  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as int,
        name: j['name'] as String,
        description: j['description'] as String? ?? '',
        price: (j['price'] as num?)?.toDouble() ?? 0, // JSON: 120 приходит как int
        category: j['category'] as String? ?? '',
        inStock: j['in_stock'] as bool? ?? true,
      );

  /// Без id — идентичность даёт сервер.
  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'in_stock': inStock,
      };

  /// «Тот же товар, другая идентичность»: id выдаёт хранилище при create.
  Product copyWith({int? id}) => Product(
        id: id ?? this.id,
        name: name,
        description: description,
        price: price,
        category: category,
        inStock: inStock,
      );
}
