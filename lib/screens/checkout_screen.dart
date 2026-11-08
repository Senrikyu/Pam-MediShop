import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../data/format.dart';
import '../data/mock_data.dart';
import '../widgets/info_row.dart';

/// Оформление заказа. С L3 форма валидируется (аптека, телефон);
/// данные пока никуда не сохраняются — состояние придёт на L4.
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

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return; // невалидно — ошибки на экране
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Заказ оформлен. Самовывоз: $_pharmacy')),
    );
    // go: переход в другой раздел (вкладку «Заказы»)
    context.go('/orders');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = mockCart.fold<double>(0, (sum, item) => sum + item.total);
    final count = mockCart.fold<int>(0, (sum, item) => sum + item.qty);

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
                    InfoRow(label: 'Товаров', value: '$count шт.'),
                    const InfoRow(
                      label: 'Оплата',
                      value: 'В аптеке при получении',
                    ),
                    const Divider(height: 24),
                    InfoRow(label: 'Итого', value: formatPrice(total)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              child: const Text('Подтвердить заказ'),
            ),
          ],
        ),
      ),
    );
  }
}
