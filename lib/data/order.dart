/// Заказ — вторая сущность темы, которую пользователь создаёт сам
/// (форма оформления заказа) и может удалить из истории.
class Order {
  final int id;
  final String date;
  final String pharmacy;
  final String status;
  final String itemsSummary;
  final double total;
  final String phone;
  final String comment;

  const Order({
    required this.id,
    required this.date,
    required this.pharmacy,
    required this.status,
    required this.itemsSummary,
    required this.total,
    this.phone = '',
    this.comment = '',
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as int,
        date: j['date'] as String? ?? '',
        pharmacy: j['pharmacy'] as String,
        status: j['status'] as String? ?? 'Принят',
        itemsSummary: j['items_summary'] as String? ?? '',
        total: (j['total'] as num?)?.toDouble() ?? 0,
        phone: j['phone'] as String? ?? '',
        comment: j['comment'] as String? ?? '',
      );

  /// Без id — его даёт сервер (201 + созданный заказ в ответе).
  Map<String, dynamic> toJson() => {
        'date': date,
        'pharmacy': pharmacy,
        'status': status,
        'items_summary': itemsSummary,
        'total': total,
        'phone': phone,
        'comment': comment,
      };

  /// id нового заказа даёт хранилище (на L5 — сервер), а не форма.
  Order copyWith({int? id}) => Order(
        id: id ?? this.id,
        date: date,
        pharmacy: pharmacy,
        status: status,
        itemsSummary: itemsSummary,
        total: total,
        phone: phone,
        comment: comment,
      );
}
