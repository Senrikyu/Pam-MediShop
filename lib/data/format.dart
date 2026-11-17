/// Цена в формате «18,50 MDL».
String formatPrice(double value) {
  return '${value.toStringAsFixed(2).replaceAll('.', ',')} MDL';
}

/// Дата в формате «17.11.2026».
String formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year}';
}
