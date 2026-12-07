import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/admin_api.dart';
import '../data/constants.dart';
import '../data/format.dart';
import '../data/product.dart';
import '../data/product_repository.dart';
import '../data/result.dart';
import '../models/catalog_model.dart';
import '../widgets/category_style.dart';
import '../widgets/error_view.dart';
import '../widgets/status_badge.dart';

/// L6: админ-панель — три вкладки: заказы всех клиентов (смена статуса),
/// товары (добавить / изменить / удалить) и статистика аптеки.
/// Открывается из профиля только у админа; сервер всё равно проверяет роль
/// сам (403), кнопка в профиле — лишь удобство, а не защита.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Админ-панель'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.receipt_long), text: 'Заказы'),
              Tab(icon: Icon(Icons.medication), text: 'Товары'),
              Tab(icon: Icon(Icons.bar_chart), text: 'Статистика'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_OrdersTab(), _ProductsTab(), _StatsTab()],
        ),
      ),
    );
  }
}

// ─────────────────────────── Заказы ───────────────────────────

class _OrdersTab extends StatefulWidget {
  const _OrdersTab();

  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab> {
  String? _filter; // null — все статусы
  bool _loading = true;
  String? _error;
  List<AdminOrder> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await context.read<AdminApi>().orders(status: _filter);
    if (!mounted) return;
    setState(() {
      _loading = false;
      switch (result) {
        case Ok(:final value):
          _items = value;
        case Err(:final msg):
          _error = msg;
      }
    });
  }

  Future<void> _changeStatus(AdminOrder item, String status) async {
    final result =
        await context.read<AdminApi>().setStatus(item.order.id, status);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case Ok():
        messenger.showSnackBar(SnackBar(
          content: Text('Заказ №${item.order.id}: «$status»'),
        ));
        _load(); // список (и фильтр) пересчитываются с сервера
      case Err(:final msg):
        messenger.showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      body = ErrorView(message: _error!, onRetry: _load);
    } else if (_items.isEmpty) {
      body = const Center(child: Text('Заказов нет'));
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) => _AdminOrderCard(
            key: ValueKey(_items[index].order.id),
            item: _items[index],
            onStatus: (s) => _changeStatus(_items[index], s),
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            children: [
              for (final s in [null, ...AdminApi.statuses])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(s ?? 'Все'),
                    selected: _filter == s,
                    onSelected: (_) {
                      setState(() => _filter = s);
                      _load();
                    },
                  ),
                ),
            ],
          ),
        ),
        Expanded(child: body),
      ],
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  final AdminOrder item;
  final ValueChanged<String> onStatus;

  const _AdminOrderCard({super.key, required this.item, required this.onStatus});

  @override
  Widget build(BuildContext context) {
    final order = item.order;
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Заказ №${order.id} · ${order.date}',
                      style: textTheme.titleMedium),
                ),
                StatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 6),
            Text('${item.customerName} · ${item.customerEmail}',
                style: textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            Text('Тел.: ${order.phone}', style: muted),
            const SizedBox(height: 6),
            Text(order.itemsSummary),
            Text(order.pharmacy, style: muted),
            if (order.comment.isNotEmpty)
              Text('Комментарий: ${order.comment}', style: muted),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(formatPrice(order.total),
                      style: textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                PopupMenuButton<String>(
                  onSelected: onStatus,
                  itemBuilder: (_) => [
                    for (final s in AdminApi.statuses)
                      PopupMenuItem(
                        value: s,
                        enabled: s != order.status,
                        child: Text(s),
                      ),
                  ],
                  child: const Chip(
                    avatar: Icon(Icons.swap_horiz, size: 18),
                    label: Text('Сменить статус'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── Товары ───────────────────────────

class _ProductsTab extends StatefulWidget {
  const _ProductsTab();

  @override
  State<_ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<_ProductsTab> {
  bool _loading = true;
  String? _error;
  List<Product> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result =
        await context.read<ProductRepository>().fetchAll(limit: 100);
    if (!mounted) return;
    setState(() {
      _loading = false;
      switch (result) {
        case Ok(:final value):
          _items = value;
        case Err(:final msg):
          _error = msg;
      }
    });
  }

  /// Любая мутация: показать итог, перечитать список и каталог покупателя.
  Future<void> _apply(Future<Result<Object?>> action, String done) async {
    final result = await action;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case Ok():
        messenger.showSnackBar(SnackBar(content: Text(done)));
        context.read<CatalogModel>().load(); // каталог увидит изменения
        _load();
      case Err(:final msg):
        messenger.showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _edit([Product? product]) async {
    final repo = context.read<ProductRepository>();
    final edited = await showDialog<Product>(
      context: context,
      builder: (_) => _ProductDialog(product: product),
    );
    if (edited == null) return; // закрыли без сохранения
    await _apply(
      product == null ? repo.create(edited) : repo.update(edited),
      product == null ? 'Товар добавлен' : 'Товар сохранён',
    );
  }

  Future<void> _delete(Product product) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Удалить товар?'),
        content: Text(product.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Нет'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _apply(
        context.read<ProductRepository>().delete(product.id), 'Товар удалён');
  }

  /// Быстрое переключение «в наличии / нет» прямо из списка.
  Future<void> _toggleStock(Product p, bool inStock) => _apply(
        context.read<ProductRepository>().update(Product(
          id: p.id,
          name: p.name,
          description: p.description,
          price: p.price,
          category: p.category,
          inStock: inStock,
        )),
        inStock ? 'Снова в наличии' : 'Отмечено: нет в наличии',
      );

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      body = ErrorView(message: _error!, onRetry: _load);
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88), // место под FAB
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final p = _items[index];
          return Card(
            key: ValueKey(p.id),
            child: ListTile(
              leading: CategoryIcon(category: p.category, size: 44),
              title: Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text('${formatPrice(p.price)} · ${p.category}'),
              onTap: () => _edit(p),
              onLongPress: () => _delete(p),
              trailing: Switch(
                value: p.inStock,
                onChanged: (v) => _toggleStock(p, v),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('Товар'),
      ),
    );
  }
}

/// Форма товара: создание (product == null) или редактирование.
/// Возвращает готовый Product через Navigator.pop, сохраняет — вкладка.
class _ProductDialog extends StatefulWidget {
  final Product? product;

  const _ProductDialog({this.product});

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.product?.name);
  late final _priceCtrl = TextEditingController(
      text: widget.product?.price.toStringAsFixed(2));
  late final _descCtrl =
      TextEditingController(text: widget.product?.description);
  late String _category = widget.product?.category.isNotEmpty == true
      ? widget.product!.category
      : categories[1];
  late bool _inStock = widget.product?.inStock ?? true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  double? _parsePrice(String? v) =>
      double.tryParse((v ?? '').trim().replaceAll(',', '.'));

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Product(
        id: widget.product?.id ?? 0, // новый id даст сервер
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: _parsePrice(_priceCtrl.text)!,
        category: _category,
        inStock: _inStock,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // категории из справочника, без «Все»; старая категория тоже допустима
    final options = {...categories.skip(1), _category}.toList();
    return AlertDialog(
      title: Text(widget.product == null ? 'Новый товар' : 'Изменить товар'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Название'),
                validator: (v) => (v ?? '').trim().length < 3
                    ? 'Минимум 3 символа'
                    : null,
              ),
              TextFormField(
                controller: _priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Цена', suffixText: 'MDL'),
                validator: (v) {
                  final price = _parsePrice(v);
                  if (price == null) return 'Введите число, например 18.50';
                  if (price <= 0) return 'Цена должна быть больше 0';
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Категория'),
                items: [
                  for (final c in options)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _category = v!),
              ),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Описание'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _inStock,
                onChanged: (v) => setState(() => _inStock = v),
                title: const Text('В наличии'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(onPressed: _save, child: const Text('Сохранить')),
      ],
    );
  }
}

// ─────────────────────────── Статистика ───────────────────────────

class _StatsTab extends StatefulWidget {
  const _StatsTab();

  @override
  State<_StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<_StatsTab> {
  late Future<Result<AdminStats>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AdminApi>().stats();
  }

  void _reload() => setState(() => _future = context.read<AdminApi>().stats());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _future,
      builder: (context, snapshot) => switch (snapshot.data) {
        null => const Center(child: CircularProgressIndicator()),
        Err(:final msg) => ErrorView(message: msg, onRetry: _reload),
        Ok(:final value) => RefreshIndicator(
            onRefresh: () async => _reload(),
            child: _StatsView(stats: value),
          ),
      },
    );
  }
}

class _StatsView extends StatelessWidget {
  final AdminStats stats;

  const _StatsView({required this.stats});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tiles = [
      ('Выручка', formatPrice(stats.revenue), Icons.payments, const Color(0xFF43A047)),
      ('Заказы', '${stats.orders}', Icons.receipt_long, const Color(0xFF1E88E5)),
      ('Клиенты', '${stats.users}', Icons.people, const Color(0xFF8E24AA)),
      ('Нет в наличии', '${stats.outOfStock} из ${stats.products}',
          Icons.inventory_2, const Color(0xFFFB8C00)),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.5,
          children: [
            for (final (label, value, icon, color) in tiles)
              Card(
                color: color.withValues(alpha: 0.12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(icon, color: color),
                      Text(value,
                          style: textTheme.titleLarge?.copyWith(
                              color: color, fontWeight: FontWeight.w700)),
                      Text(label, style: textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Заказы по статусам', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final MapEntry(:key, :value) in stats.byStatus.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(width: 130, child: StatusBadge(status: key)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: stats.orders == 0 ? 0 : value / stats.orders,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text('$value', style: textTheme.titleSmall),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
