# Flutter grocery demo

A small Flutter app for the owner of a grocery shop (*tiệm tạp hóa*): log in, then see revenue, stock and customer debts on one dashboard. One code base for web, Android and iOS. The texts of the app are in Vietnamese.

> This is a demo for testing. All goods, amounts, customers and the account are made up, there is no server, and changes are gone after a reload.

![Dashboard on a computer](docs/desktop-dashboard.png)

| Login | Dashboard | Stock |
| --- | --- | --- |
| ![Login on a phone](docs/phone-login.png) | ![Dashboard on a phone](docs/phone-dashboard.png) | ![Stock on a phone](docs/phone-stock.png) |

## Features

**Login**

- With a username or a Vietnamese mobile number, and a password. Forms such as `0905 550 123` and `+84 905 550 123` work.
- Clear messages for empty fields, wrong numbers and a wrong password.
- On a phone the fields move to the top while you type, so the keyboard does not cover them.

**Dashboard**

- Revenue for today, 7 days or 30 days, compared with the period before. Gross profit, number of orders and average order.
- A chart that shows the value of each bar when you tap it.
- Best sellers, and revenue by group of goods.
- Stock: money tied up, goods to order, goods that have not sold for a long time, and a search that ignores accents.
- Add stock and mark a debt as paid. Both can be undone.

## Demo account

| Username | Phone | Password |
| --- | --- | --- |
| `cotu` | `0905 550 123` | `taphoa123` |

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install). The app was built with Flutter 3.50.4.

```bash
flutter pub get
```

```bash
flutter run -d chrome
```

For a phone or an emulator, use `flutter devices` to find its ID, then `flutter run -d <ID>`.

Run the tests:

```bash
flutter test
```

Build the web version:

```bash
flutter build web --release --no-web-resources-cdn
```

## Structure

| Path | Content |
| --- | --- |
| `lib/main.dart` | Start of the app, change between login and dashboard |
| `lib/screens/` | The two screens |
| `lib/widgets/` | Chart, stock list and the drawing of the shelf |
| `lib/data/auth.dart` | Checks of the login fields, and the demo account |
| `lib/data/store.dart` | Goods, debts, sample data and all calculations |
| `lib/theme.dart`, `lib/motion.dart`, `lib/format.dart` | Colors, animations, money and dates |
| `web/index.html` | Page around the web version, with the fix for the keyboard on phones |
| `test/widget_test.dart` | Tests of the calculations, the login, the layouts and the actions |

There is no package for state management. `Store` is a `ChangeNotifier`, and all figures come from the number of goods sold, so they always agree.

## What is tested

| Platform | State |
| --- | --- |
| Web | Tested in Chromium, at the sizes of a phone, a tablet and a computer |
| Android, iOS | The project files are there. Not built or run yet |

## Known limits

- The login is not secure: the account is in the code. Replace `DemoAuth` with a server before real use.
- The data is not saved. Replace `Store.sample` to use real data.
- Scrolling on the web is not fully smooth on some phones.

## Font

[Be Vietnam Pro](https://github.com/bettergui/BeVietnamPro), under the SIL Open Font License. The text is in [fonts/OFL.txt](fonts/OFL.txt).
