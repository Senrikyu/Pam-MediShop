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
