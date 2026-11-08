// Зашитые в код данные L2. Реалистичны для аптеки: проблемы layout-а
// (длинные названия, цены с копейками) видны сразу, а не на L5.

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
}

class CartItem {
  final Product product;
  final int qty;

  const CartItem(this.product, this.qty);

  double get total => product.price * qty;
}

class Order {
  final int id;
  final String date;
  final String pharmacy;
  final String status;
  final String itemsSummary;
  final double total;

  const Order({
    required this.id,
    required this.date,
    required this.pharmacy,
    required this.status,
    required this.itemsSummary,
    required this.total,
  });
}

const categories = [
  'Все',
  'Обезболивающие',
  'Простуда и грипп',
  'Желудок',
  'Витамины',
  'Аллергия',
  'Антисептики',
];

const pharmacies = [
  'Аптека №1 — ул. Штефан чел Маре, 12',
  'Аптека №2 — бул. Дачия, 45',
  'Аптека №3 — ул. Албишоара, 8',
];

const mockProducts = [
  Product(
    id: 1,
    name: 'Парацетамол 500 мг, 10 таблеток',
    description:
        'Жаропонижающее и обезболивающее средство. Применяется при '
        'повышенной температуре, головной и зубной боли. Принимать после еды, '
        'запивая водой.',
    price: 18.50,
    category: 'Обезболивающие',
  ),
  Product(
    id: 2,
    name: 'Ибупрофен 200 мг, 20 таблеток, покрытых оболочкой',
    description:
        'Нестероидное противовоспалительное средство. Снижает температуру, '
        'уменьшает боль и воспаление. Не рекомендуется принимать натощак.',
    price: 32.00,
    category: 'Обезболивающие',
  ),
  Product(
    id: 3,
    name: 'Аспирин Кардио 100 мг, 28 таблеток',
    description:
        'Ацетилсалициловая кислота в кишечнорастворимой оболочке. '
        'Применяется по назначению врача для профилактики тромбообразования.',
    price: 74.90,
    category: 'Обезболивающие',
  ),
  Product(
    id: 4,
    name: 'Нафтизин 0,1% капли назальные, 10 мл',
    description:
        'Сосудосуживающие капли при насморке и заложенности носа. '
        'Не применять дольше 5–7 дней подряд.',
    price: 21.40,
    category: 'Простуда и грипп',
  ),
  Product(
    id: 5,
    name: 'Терафлю Экстра порошок, 10 пакетиков',
    description:
        'Комбинированное средство при простуде и гриппе: снижает '
        'температуру, облегчает боль в горле и заложенность носа.',
    price: 142.00,
    category: 'Простуда и грипп',
    inStock: false,
  ),
  Product(
    id: 6,
    name: 'Активированный уголь 250 мг, 20 таблеток',
    description:
        'Энтеросорбент. Помогает при пищевых отравлениях, вздутии '
        'и диарее. Принимать отдельно от других лекарств.',
    price: 12.80,
    category: 'Желудок',
  ),
  Product(
    id: 7,
    name: 'Смекта порошок для суспензии, 10 пакетиков',
    description:
        'Противодиарейное средство природного происхождения. Содержимое '
        'пакетика разводят в половине стакана воды.',
    price: 98.60,
    category: 'Желудок',
  ),
  Product(
    id: 8,
    name: 'Витамин C 1000 мг, 30 шипучих таблеток',
    description:
        'Источник витамина C для поддержки иммунитета. Таблетку '
        'растворяют в стакане воды.',
    price: 87.00,
    category: 'Витамины',
  ),
  Product(
    id: 9,
    name: 'Магний B6, 50 таблеток',
    description:
        'Комплекс магния и витамина B6. Применяется при повышенной '
        'утомляемости и нагрузках.',
    price: 118.50,
    category: 'Витамины',
  ),
  Product(
    id: 10,
    name: 'Супрастин 25 мг, 20 таблеток',
    description:
        'Антигистаминное средство при аллергическом рините, крапивнице '
        'и кожном зуде. Может вызывать сонливость.',
    price: 56.30,
    category: 'Аллергия',
  ),
  Product(
    id: 11,
    name: 'Пантенол спрей 130 г',
    description:
        'Средство для ухода за кожей после ожогов и раздражений. '
        'Наносить на очищенную поверхность 1–2 раза в день.',
    price: 165.00,
    category: 'Антисептики',
  ),
  Product(
    id: 12,
    name: 'Перекись водорода 3%, 100 мл',
    description:
        'Антисептик для обработки ран и ссадин. Только для наружного '
        'применения.',
    price: 8.90,
    category: 'Антисептики',
  ),
];

// Корзина: набор товаров из mockProducts (на L4 станет состоянием).
final mockCart = [
  CartItem(mockProducts[0], 2),
  CartItem(mockProducts[3], 1),
  CartItem(mockProducts[7], 1),
];

const mockOrders = [
  Order(
    id: 1042,
    date: '06.11.2026',
    pharmacy: 'Аптека №1 — ул. Штефан чел Маре, 12',
    status: 'Готов к выдаче',
    itemsSummary: 'Парацетамол 500 мг ×2, Витамин C ×1',
    total: 124.00,
  ),
  Order(
    id: 1038,
    date: '02.11.2026',
    pharmacy: 'Аптека №2 — бул. Дачия, 45',
    status: 'Принят',
    itemsSummary: 'Ибупрофен 200 мг ×1, Нафтизин ×1',
    total: 53.40,
  ),
  Order(
    id: 1027,
    date: '24.10.2026',
    pharmacy: 'Аптека №1 — ул. Штефан чел Маре, 12',
    status: 'Выдан',
    itemsSummary: 'Смекта ×2, Активированный уголь ×1',
    total: 210.00,
  ),
  Order(
    id: 1015,
    date: '10.10.2026',
    pharmacy: 'Аптека №3 — ул. Албишоара, 8',
    status: 'Отменён',
    itemsSummary: 'Терафлю Экстра ×1',
    total: 142.00,
  ),
];
