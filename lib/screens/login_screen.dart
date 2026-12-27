import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/auth.dart';
import '../motion.dart';
import '../theme.dart';
import '../widgets/shelf.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth, required this.onLogin});

  final Auth auth;
  final ValueChanged<User> onLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _closedHeight = 56.0;

  final _scroll = ScrollController();
  Timer? _leaving;

  /// While the user types on a phone, the fields move to the top, so no keyboard can cover them.
  /// A page inside a frame cannot find out how high the keyboard is.
  bool _typing = false;

  @override
  void dispose() {
    _leaving?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _focusChanged(bool focused) {
    _leaving?.cancel();
    if (focused && hasScreenKeyboard(context)) {
      setState(() => _typing = true);
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } else {
      // The focus is gone for a moment when it moves from one field to the other.
      _leaving = Timer(const Duration(milliseconds: 200), () {
        if (mounted) setState(() => _typing = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: _focusChanged,
      child: _LoginForm(auth: widget.auth, onLogin: widget.onLogin, typing: _typing),
    );
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth >= 820) {
            return Row(
              children: [
                const Expanded(flex: 11, child: ShelfPicture()),
                Expanded(
                  flex: 9,
                  child: Center(
                    child: SingleChildScrollView(padding: const EdgeInsets.all(40), child: form),
                  ),
                ),
              ],
            );
          }
          final height = (box.maxHeight * .32).clamp(150.0, 300.0);
          return SingleChildScrollView(
            controller: _scroll,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _typing ? 1 : 0),
              duration: motion(context, 300),
              curve: motionCurve,
              builder: (context, closed, picture) => Column(
                children: [
                  ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: 1 - closed * (1 - _closedHeight / height),
                      child: picture,
                    ),
                  ),
                  Padding(padding: EdgeInsets.fromLTRB(20, 24 - 10 * closed, 20, 24), child: form),
                ],
              ),
              child: SizedBox(height: height, child: const ShelfPicture()),
            ),
          );
        },
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.auth, required this.onLogin, required this.typing});

  final Auth auth;
  final ValueChanged<User> onLogin;
  final bool typing;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _form = GlobalKey<FormState>();
  final _account = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true, _busy = false, _tried = false;
  String? _error;

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _tried = true;
    });
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    User? user;
    String? error;
    try {
      user = await widget.auth.login(_account.text, _password.text);
      if (user == null) error = 'Tài khoản hoặc mật khẩu không đúng.';
    } on Exception {
      error = 'Chưa kết nối được. Kiểm tra mạng rồi thử lại.';
    }
    if (!mounted) return;
    if (user != null) {
      TextInput.finishAutofillContext();
      widget.onLogin(user);
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  void _fillDemo() {
    _account.text = DemoAuth.user.username;
    _password.text = DemoAuth.password;
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: AutofillGroup(
        child: Form(
          key: _form,
          autovalidateMode: _tried ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: const Text(
                  'Tạp hóa Cô Tư',
                  style: TextStyle(fontSize: 36, height: 1.15, fontWeight: FontWeight.w700),
                ),
              ),
              AnimatedSize(
                duration: motion(context, 300),
                curve: motionCurve,
                alignment: Alignment.topCenter,
                child: widget.typing
                    ? const SizedBox(width: double.infinity, height: 14)
                    : const Padding(
                        padding: EdgeInsets.only(top: 8, bottom: 28),
                        child: Text(
                          'Đăng nhập để xem doanh thu và hàng trong kho.',
                          style: TextStyle(fontSize: 16, height: 1.5, color: Palette.muted),
                        ),
                      ),
              ),
              TextFormField(
                key: const Key('account'),
                controller: _account,
                enabled: !_busy,
                validator: validateAccount,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username, AutofillHints.telephoneNumber],
                decoration: const InputDecoration(
                  labelText: 'Tên đăng nhập hoặc số điện thoại',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('password'),
                controller: _password,
                enabled: !_busy,
                validator: validatePassword,
                obscureText: _hidden,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Mật khẩu',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _hidden ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    onPressed: () => setState(() => _hidden = !_hidden),
                    icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  ),
                ),
              ),
              AnimatedSize(
                duration: motion(context, 200),
                curve: motionCurve,
                alignment: Alignment.topCenter,
                child: _error == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Semantics(
                          liveRegion: true,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Palette.paleRed, borderRadius: BorderRadius.circular(10)),
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFF8E140B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('submit'),
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, semanticsLabel: 'Đang đăng nhập'),
                      )
                    : const Text('Đăng nhập'),
              ),
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 16),
              const Text('Bản dùng thử, tài khoản mẫu', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              const SelectableText(
                'cotu hoặc 0905 550 123, mật khẩu ${DemoAuth.password}',
                style: TextStyle(fontSize: 15, height: 1.5, color: Palette.muted),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const Key('demo'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                    foregroundColor: Palette.blue,
                  ),
                  onPressed: _busy ? null : _fillDemo,
                  child: const Text(
                    'Vào bằng tài khoản mẫu',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
