/// 248 → « 248 », 12400 → « 12,4K » (FR) / « 12.4K » (EN), 1 500 000 → « 1,5M ».
String formatCount(int n, {String locale = 'fr'}) {
  if (n < 1000) return n.toString();
  final decimal = locale.startsWith('fr') ? ',' : '.';
  final double v;
  final String suffix;
  if (n >= 1000000) {
    v = n / 1000000;
    suffix = 'M';
  } else {
    v = n / 1000;
    suffix = 'K';
  }
  var s = v.toStringAsFixed(1);
  if (s.endsWith('.0')) s = s.substring(0, s.length - 2);
  return '${s.replaceAll('.', decimal)}$suffix';
}
