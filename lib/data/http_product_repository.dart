import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_message.dart';
import 'product.dart';
import 'product_repository.dart';
import 'result.dart';
import 'token_store.dart';

/// Вторая реализация интерфейса L4 — настоящий backend по http.
/// Экраны и модели об этой замене не знают.
class HttpProductRepository implements ProductRepository {
  HttpProductRepository(this.baseUrl, this.tokens, {this.onUnauthorized});

  final String baseUrl;
  final TokenStore tokens;
  final void Function()? onUnauthorized; // решает корень: назад на login

  static const _timeout = Duration(seconds: 8);

  Future<Map<String, String>> _headers() async => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await tokens.read() ?? ''}', // C8: Bearer
      };

  // 401 = пропуск умер: token выбрасывается (C9), корень навигирует.
  Future<String> _sessionDied() async {
    await tokens.clear();
    onUnauthorized?.call();
    return 'Сессия истекла — войдите снова';
  }

  /// Общий скелет каждого запроса: три слоя отказа (C8).
  Future<Result<T>> _call<T>(
    Future<http.Response> Function(Map<String, String> headers) request,
    int okStatus,
    T Function(http.Response res) parse,
  ) async {
    try {
      final res = await request(await _headers()).timeout(_timeout);
      if (res.statusCode == 401) return Err(await _sessionDied());
      if (res.statusCode != okStatus) return Err(apiMessage(res)); // слой 2
      return Ok(parse(res));
    } on SocketException {
      return const Err('Нет сети — повторите попытку'); // слой 1: дорога
    } on http.ClientException {
      return const Err('Нет сети — повторите попытку');
    } on TimeoutException {
      return const Err('Сервер не отвечает');
    } on FormatException {
      return const Err('Ответ не тот, что обещан'); // слой 3: тело-сюрприз
    } on TypeError {
      return const Err('Ответ не тот, что обещан');
    }
  }

  Product _one(http.Response res) =>
      Product.fromJson(jsonDecode(res.body) as Map<String, dynamic>);

  @override
  Future<Result<List<Product>>> fetchAll(
      {int page = 1, int limit = 20, String? search}) {
    final uri = Uri.parse('$baseUrl/products').replace(queryParameters: {
      'page': '$page',
      'limit': '$limit',
      if (search != null && search.isNotEmpty) 'search': search,
    });
    return _call(
      (h) => http.get(uri, headers: h),
      200,
      (res) {
        // пагинированный конверт {items, page, limit, total}
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return (data['items'] as List)
            .map((e) => Product.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  @override
  Future<Result<Product>> fetchById(int id) => _call(
        (h) => http.get(Uri.parse('$baseUrl/products/$id'), headers: h),
        200, // 404 → apiMessage → «Запись не существует»
        _one,
      );

  @override
  Future<Result<Product>> create(Product product) => _call(
        (h) => http.post(Uri.parse('$baseUrl/products'),
            headers: h, body: jsonEncode(product.toJson())),
        201, // id даёт сервер
        _one,
      );

  @override
  Future<Result<Product>> update(Product product) => _call(
        (h) => http.put(Uri.parse('$baseUrl/products/${product.id}'),
            headers: h, body: jsonEncode(product.toJson())),
        200,
        _one,
      );

  @override
  Future<Result<void>> delete(int id) => _call(
        (h) => http.delete(Uri.parse('$baseUrl/products/$id'), headers: h),
        204,
        (_) {}, // 204: тело ПУСТОЕ — jsonDecode на нём не вызываем
      );
}
