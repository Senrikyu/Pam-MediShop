/// Цена в формате «18,50 MDL».
String formatPrice(double value) {
  return '${value.toStringAsFixed(2).replaceAll('.', ',')} MDL';
}
