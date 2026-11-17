import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/constants.dart';
import '../data/format.dart';
import '../data/order.dart';
import '../models/cart_model.dart';
import '../models/orders_model.dart';
import '../widgets/info_row.dart';

/// Оформление заказа. Валидация L3 нетронута; с L4 валидный submit
/// ПИШЕТ заказ в модель через хранилище, а не только показывает SnackBar.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  String? _pharmacy;
  bool _busy = false; // эфемерное: гасит кнопку на время «запроса»

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return; // валидация L3, нетронута
    final cart = context.read<CartModel>(); // read: действие, а не слежка
    if (cart.isEmpty) return;

    final draft = Order(
      id: 0, // временный id — настоящий даст хранилище (на L5: сервер)
      date: formatDate(DateTime.now()),
      pharmacy: _pharmacy!,
      status: 'Принят',
      itemsSummary: cart.summary,
      total: cart.total,
      phone: '+373 ${_phoneCtrl.text}',
      comment: _commentCtrl.text.trim(),
    );

    setState(() => _busy = true);
    final error = await context.read<OrdersModel>().add(draft);
    if (!mounted) return; // экран мог закрыться, пока «запрос» летел
    setState(() => _busy = false);

    final messenger = ScaffoldMessenger.of(context);
    if (error != null) {
      // данные остаются в полях — можно повторить
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    cart.clear(); // заказ оформлен — корзина пустеет (значок тоже)
    messenger.showSnackBar(
      SnackBar(content: Text('Заказ оформлен. Самовывоз: $_pharmacy')),
    );
    // список заказов УЖЕ вырос: notifyListeners известил его.
    // pop — форма уходит из стека корзины, go — прыжок во вкладку «Заказы».
    GoRouter.of(context)
      ..pop()
      ..go('/orders');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cart = context.watch<CartModel>(); // сводка всегда актуальна

    return Scaffold(
      appBar: AppBar(title: const Text('Оформление заказа')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Самовывоз', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Аптека самовывоза',
                prefixIcon: Icon(Icons.local_pharmacy_outlined),
                border: OutlineInputBorder(),
              ),
              items: [
                for (final pharmacy in pharmacies)
                  DropdownMenuItem(
                    value: pharmacy,
                    child: Text(pharmacy, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => _pharmacy = value,
              validator: (value) => value == null ? 'Выберите аптеку' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              // в поле нельзя ввести ничего, кроме цифр, не больше 8
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: const InputDecoration(
                labelText: 'Контактный телефон',
                hintText: '69123456',
                prefixText: '+373 ',
                prefixIcon: Icon(Icons.phone_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final phone = value ?? '';
                if (phone.isEmpty) return 'Введите номер телефона';
                if (phone.length != 8) {
                  return 'Номер состоит из 8 цифр, например 69123456';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _commentCtrl,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Комментарий к заказу (необязательно)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ваш заказ', style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    InfoRow(label: 'Товаров', value: '${cart.count} шт.'),
                    const InfoRow(
                      label: 'Оплата',
                      value: 'В аптеке при получении',
                    ),
                    const Divider(height: 24),
                    InfoRow(label: 'Итого', value: formatPrice(cart.total)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              // пустая корзина или запрос в полёте — кнопка недоступна
              onPressed: _busy || cart.isEmpty ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Подтвердить заказ'),
            ),
          ],
        ),
      ),
    );
  }
}
