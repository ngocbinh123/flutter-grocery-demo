String formatNumber(num value) {
  final digits = value.round().abs().toString();
  final buffer = StringBuffer(value.round() < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String formatMoney(num value) => '${formatNumber(value)} ₫';

/// "12,5 tr" for 12.500.000 and "850 k" for 850.000.
String shortMoney(num value) {
  String decimal(double v) => v.toStringAsFixed(v >= 100 ? 0 : 1).replaceAll('.', ',').replaceAll(RegExp(r',0$'), '');
  if (value >= 1e9) return '${decimal(value / 1e9)} tỷ';
  if (value >= 1e6) return '${decimal(value / 1e6)} tr';
  return '${formatNumber(value / 1000)} k';
}

String formatDay(DateTime day) => '${day.day}/${day.month}';

const _weekdays = ['Thứ hai', 'Thứ ba', 'Thứ tư', 'Thứ năm', 'Thứ sáu', 'Thứ bảy', 'Chủ nhật'];

String formatDate(DateTime day) => '${_weekdays[day.weekday - 1]}, ${day.day}/${day.month}/${day.year}';

/// Finds "mi" in "Mì Hảo Hảo".
String withoutAccents(String text) {
  const groups = {
    'a': 'àáảãạăằắẳẵặâầấẩẫậ',
    'e': 'èéẻẽẹêềếểễệ',
    'i': 'ìíỉĩị',
    'o': 'òóỏõọôồốổỗộơờớởỡợ',
    'u': 'ùúủũụưừứửữự',
    'y': 'ỳýỷỹỵ',
    'd': 'đ',
  };
  var result = text.toLowerCase();
  groups.forEach((plain, accents) => result = result.replaceAll(RegExp('[$accents]'), plain));
  return result;
}
