import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'data/auth.dart';
import 'data/store.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'motion.dart';
import 'theme.dart';
import 'web/url_stub.dart' if (dart.library.js_interop) 'web/url_web.dart';

void main() {
  configureUrls();
  WidgetsFlutterBinding.ensureInitialized();
  // On the web this puts a real <input> over each text field, so a tap opens the keyboard of the phone,
  // also when the app runs inside a frame of another page. It helps screen readers too.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  runApp(const GroceryApp());
}

class GroceryApp extends StatefulWidget {
  const GroceryApp({super.key, this.auth = const DemoAuth()});

  final Auth auth;

  @override
  State<GroceryApp> createState() => _GroceryAppState();
}

class _GroceryAppState extends State<GroceryApp> {
  User? _user;
  Store? _store;

  void _enter(User user) => setState(() {
    _user = user;
    _store = Store.sample(DateTime.now());
  });

  void _leave() => setState(() {
    _user = null;
    _store = null;
  });

  @override
  Widget build(BuildContext context) {
    final user = _user, store = _store;
    final page = ValueKey(user == null ? 'login' : 'dashboard');
    return MaterialApp(
      title: 'Tạp hóa Cô Tư',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: motionCurve,
        // Only the new page moves. The old one stays behind it, which is less work for a phone.
        transitionBuilder: (child, animation) => child.key != page
            ? child
            : FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, .05), end: Offset.zero).animate(animation),
                  child: child,
                ),
              ),
        child: user == null || store == null
            ? LoginScreen(key: page, auth: widget.auth, onLogin: _enter)
            : DashboardScreen(key: page, user: user, store: store, onLogout: _leave),
      ),
    );
  }
}
