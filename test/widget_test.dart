import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tap_hoa/data/auth.dart';
import 'package:tap_hoa/data/store.dart';
import 'package:tap_hoa/format.dart';
import 'package:tap_hoa/main.dart';

Future<void> open(WidgetTester tester, [Size size = const Size(1280, 900)]) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const GroceryApp());
}

Future<void> login(WidgetTester tester, String account, String password) async {
  await tester.enterText(find.byKey(const Key('account')), account);
  await tester.enterText(find.byKey(const Key('password')), password);
  await tester.ensureVisible(find.byKey(const Key('submit')));
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

void main() {
  test('phone numbers', () {
    expect(normalizePhone('+84 905 550 123'), '0905550123');
    expect(normalizePhone('84905550123'), '0905550123');
    expect(normalizePhone('0905.550.123'), '0905550123');
    expect(normalizePhone('0105550123'), isNull);
    expect(normalizePhone('090555012'), isNull);
  });

  test('account must be a username or a phone number', () {
    for (final text in ['cotu', '0905 550 123']) {
      expect(validateAccount(text), isNull);
    }
    for (final text in ['', 'ab', '12345', 'cô tư']) {
      expect(validateAccount(text), isNotNull);
    }
  });

  test('money', () {
    expect(formatMoney(12450000), '12.450.000 ₫');
    expect(shortMoney(12500000), '12,5 tr');
    expect(shortMoney(3000000), '3 tr');
    expect(withoutAccents('Mì Đường'), 'mi duong');
  });

  test('all figures agree in every period', () {
    for (final date in [DateTime(2026, 1, 1), DateTime(2026, 12, 27), DateTime(2028, 2, 29)]) {
      final store = Store.sample(date);
      for (final period in Period.values) {
        final s = store.summarize(period);
        expect(s.bars.fold(0, (a, b) => a + b.revenue), s.revenue);
        expect(s.categories.fold(0, (a, b) => a + b.value), s.revenue);
        expect(s.profit, inExclusiveRange(0, s.revenue));
        expect(s.bars.every((b) => b.revenue > 0), isTrue);
      }
    }
  });

  for (final account in ['cotu', 'COTU', '0905550123', '+84 905 550 123']) {
    testWidgets('login with $account opens the dashboard', (tester) async {
      await open(tester);
      await login(tester, account, DemoAuth.password);
      expect(find.text('Hàng tồn kho'), findsOneWidget);
      expect(find.byKey(const Key('revenue')), findsOneWidget);
    });
  }

  testWidgets('wrong password and empty fields stay on the login', (tester) async {
    await open(tester);
    await login(tester, '', '');
    expect(find.text('Nhập mật khẩu'), findsOneWidget);
    await login(tester, 'cotu', 'sai');
    expect(find.text('Tài khoản hoặc mật khẩu không đúng.'), findsOneWidget);
    expect(find.text('Hàng tồn kho'), findsNothing);
  });

  for (final size in const [Size(360, 740), Size(768, 1024), Size(1440, 900)]) {
    testWidgets('no overflow at $size', (tester) async {
      await open(tester, size);
      await login(tester, 'cotu', DemoAuth.password);
      for (final period in Period.values) {
        await tester.tap(find.text(period.label));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('restock, undo, settle a debt, log out', (tester) async {
    await open(tester, const Size(1280, 3000));
    await login(tester, 'cotu', DemoAuth.password);
    expect(find.text('Cần nhập (5)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('restock-Cháo thịt bằm')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amount')), '0');
    await tester.tap(find.byKey(const Key('save')));
    await tester.pump();
    expect(find.text('Nhập số lớn hơn 0'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('amount')), '60');
    await tester.tap(find.byKey(const Key('save')));
    await tester.pumpAndSettle();
    expect(find.text('Cần nhập (4)'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(find.text('Cần nhập (5)'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search')), 'nuoc mam');
    await tester.pump();
    expect(find.text('Nước mắm 750 ml'), findsWidgets);
    expect(find.text('Dầu ăn 1 lít'), findsNothing);

    await tester.tap(find.byKey(const Key('settle-Bà Năm đầu hẻm')));
    await tester.pumpAndSettle();
    expect(find.text('Còn phải thu 2.075.000 ₫'), findsOneWidget);

    await tester.tap(find.byKey(const Key('logout')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('account')), findsOneWidget);
  });

  testWidgets('on a phone both fields move to the top while the user types', (tester) async {
    await open(tester, const Size(390, 700));
    // The font of the tests is wider, so the title needs two lines here and one on a phone.
    final before = tester.getRect(find.byKey(const Key('password')));
    for (final field in ['account', 'password']) {
      await tester.tap(find.byKey(Key(field)));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(const Key('account'))).top, greaterThan(56));
      expect(tester.getRect(find.byKey(const Key('password'))).bottom, lessThan(300));
      expect(tester.getRect(find.byKey(const Key('submit'))).bottom, lessThan(370));
    }
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle(const Duration(milliseconds: 250));
    expect(tester.getRect(find.byKey(const Key('password'))), before);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('on a phone the search moves to the top', (tester) async {
    await open(tester, const Size(390, 700));
    await login(tester, 'cotu', DemoAuth.password);
    await tester.ensureVisible(find.byKey(const Key('search')));
    await tester.tap(find.byKey(const Key('search')));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const Key('search'))).bottom, lessThan(100));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
