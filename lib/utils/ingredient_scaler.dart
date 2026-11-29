/// Mengalikan jumlah di awal teks bahan, mis. "1/2 sdt terasi" x2 -> "1 sdt terasi".
/// Teks tanpa angka di depan (mis. "Garam secukupnya") dibiarkan.
String scaleIngredient(String text, double factor) {
  if (factor == 1) return text;
  final m = RegExp(r'^(\d+(?:[.,]\d+)?)(?:\s*/\s*(\d+))?').firstMatch(text);
  if (m == null) return text;

  var value = double.parse(m.group(1)!.replaceAll(',', '.'));
  if (m.group(2) != null) value = value / double.parse(m.group(2)!);
  final scaled = value * factor;

  return '${_format(scaled)}${text.substring(m.end)}';
}

String _format(double v) {
  final whole = v.floor();
  final frac = v - whole;
  String f;
  if (frac < 0.125) {
    f = '';
  } else if (frac < 0.375) {
    f = '1/4';
  } else if (frac < 0.625) {
    f = '1/2';
  } else if (frac < 0.875) {
    f = '3/4';
  } else {
    return '${whole + 1}';
  }
  if (whole == 0) return f.isEmpty ? '1/4' : f;
  return f.isEmpty ? '$whole' : '$whole $f';
}
