class User {
  const User({required this.username, required this.phone, required this.name});

  final String username;
  final String phone;
  final String name;
}

abstract interface class Auth {
  /// Returns the user, or null if the account or the password is wrong.
  Future<User?> login(String account, String password);
}

/// Turns "+84 905 550 123" and "0905.550.123" into "0905550123".
/// Returns null if the text is not a Vietnamese mobile number.
String? normalizePhone(String text) {
  var digits = text.replaceAll(RegExp(r'[\s.\-()]'), '');
  if (digits.startsWith('+84')) {
    digits = '0${digits.substring(3)}';
  } else if (digits.startsWith('84') && digits.length == 11) {
    digits = '0${digits.substring(2)}';
  }
  return RegExp(r'^0[35789]\d{8}$').hasMatch(digits) ? digits : null;
}

final _username = RegExp(r'^[a-zA-Z][a-zA-Z0-9._]{2,29}$');

String? validateAccount(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Nhập tên đăng nhập hoặc số điện thoại';
  if (RegExp(r'^[+\d]').hasMatch(text)) {
    return normalizePhone(text) == null ? 'Số điện thoại cần 10 số, ví dụ 0905 550 123' : null;
  }
  return _username.hasMatch(text)
      ? null
      : 'Tên đăng nhập có từ 3 ký tự, gồm chữ không dấu, số, dấu chấm hoặc gạch dưới';
}

String? validatePassword(String? value) => (value ?? '').isEmpty ? 'Nhập mật khẩu' : null;

/// One account for the demo. It is not a real login: replace it with a server before real use.
class DemoAuth implements Auth {
  const DemoAuth();

  static const user = User(username: 'cotu', phone: '0905550123', name: 'Cô Tư');
  static const password = 'taphoa123';

  @override
  Future<User?> login(String account, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final text = account.trim();
    final known = text.toLowerCase() == user.username || normalizePhone(text) == user.phone;
    return known && password == DemoAuth.password ? user : null;
  }
}
