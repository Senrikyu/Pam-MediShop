import 'package:flutter/material.dart';

/// Цвет и иконка категории товара — чтобы каталог был «цветным»,
/// а категория узнавалась с первого взгляда. Чисто визуальная настройка.
class CategoryStyle {
  final Color color;
  final IconData icon;

  const CategoryStyle(this.color, this.icon);

  static CategoryStyle of(String category) => switch (category) {
        'Обезболивающие' => const CategoryStyle(Color(0xFFE53935), Icons.healing),
        'Простуда и грипп' =>
          const CategoryStyle(Color(0xFF1E88E5), Icons.ac_unit),
        'Желудок' => const CategoryStyle(Color(0xFF43A047), Icons.spa_outlined),
        'Витамины' => const CategoryStyle(Color(0xFFFB8C00), Icons.wb_sunny_outlined),
        'Аллергия' =>
          const CategoryStyle(Color(0xFF8E24AA), Icons.local_florist_outlined),
        'Антисептики' =>
          const CategoryStyle(Color(0xFF00ACC1), Icons.clean_hands_outlined),
        _ => const CategoryStyle(Color(0xFF1565C0), Icons.medication_outlined),
      };
}

/// Квадратная цветная плашка с иконкой категории.
class CategoryIcon extends StatelessWidget {
  final String category;
  final double size;

  const CategoryIcon({super.key, required this.category, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [style.color.withValues(alpha: 0.85), style.color],
        ),
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Icon(style.icon, color: Colors.white, size: size * 0.5),
    );
  }
}
