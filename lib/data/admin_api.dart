import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_message.dart';
import 'order.dart';
import 'result.dart';
import 'token_store.dart';

/// Заказ в админ-панели: заказ + кто его сделал.
class AdminOrder {
  final Order order;
  final String customerName;
  final String customerEmail;

  const AdminOrder(this.order, this.customerName, this.customerEmail);

  factory AdminOrder.fromJson(Map<String, dynamic> j) => AdminOrder(
        Order.fromJson(j),
        j['customerName'] as String? ?? '',
        j['customerEmail'] as String? ?? '',
      );
}

/// Сводка для вкладки «Статистика».
class AdminStats {
  final int users;
  final int orders;
  final double revenue;
  final Map<String, int> byStatus;
  final int products;
  final int outOfStock;

  const AdminStats({
    required this.users,
    required this.orders,
    required this.revenue,
    required this.byStatus,
    required this.products,
    required this.outOfStock,
  });

  factory AdminStats.fromJson(Map<String, dynamic> j) => AdminStats(
        users: j['users'] as int,
        orders: j['orders'] as int,
        revenue: (j['revenue'] as num).toDouble(),
        byStatus: (j['byStatus'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, v as int)),
        products: j['products'] as int,
        outOfStock: j['outOfStock'] as int,
      );
}

/// L6: запросы админ-панели (/admin/*). Не админ получает 403.
class AdminApi {
  AdminApi(this.baseUrl, this.tokens);

  final String baseUrl;
  final TokenStore tokens;
  static const _timeout = Duration(seconds: 8);

  static const statuses = ['Принят', 'Готов к выдаче', 'Выдан', 'Отменён'];

  Future<Map<String, String>> _headers() async => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await tokens.read() ?? ''}',
      };

  /// Тот же скелет, что в HttpProductRepository: три слоя отказа.
  Future<Result<T>> _call<T>(
    Future<http.Response> Function(Map<String, String> h) request,
    T Function(dynamic json) parse,
  ) async {
    try {
      final res = await request(await _headers()).timeout(_timeout);
      if (res.statusCode != 200) return Err(apiMessage(res));
      return Ok(parse(jsonDecode(res.body)));
    } on SocketException {
      return const Err('Нет сети — повторите попытку');
    } on http.ClientException {
      return const Err('Нет сети — повторите попытку');
    } on TimeoutException {
      return const Err('Сервер не отвечает');
    } on FormatException {
      return const Err('Ответ не тот, что обещан');
    } on TypeError {
      return const Err('Ответ не тот, что обещан');
    }
  }

  /// Все заказы всех пользователей; status — фильтр (null — все).
  Future<Result<List<AdminOrder>>> orders({String? status}) {
    final uri = Uri.parse('$baseUrl/admin/orders').replace(
      queryParameters: {if (status != null) 'status': status},
    );
    return _call(
      (h) => http.get(uri, headers: h),
      (json) => ((json as Map<String, dynamic>)['items'] as List)
          .map((e) => AdminOrder.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Result<AdminOrder>> setStatus(int orderId, String status) => _call(
        (h) => http.put(
          Uri.parse('$baseUrl/admin/orders/$orderId/status'),
          headers: h,
          body: jsonEncode({'status': status}),
        ),
        (json) => AdminOrder.fromJson(json as Map<String, dynamic>),
      );

  Future<Result<AdminStats>> stats() => _call(
        (h) => http.get(Uri.parse('$baseUrl/admin/stats'), headers: h),
        (json) => AdminStats.fromJson(json as Map<String, dynamic>),
      );
}
