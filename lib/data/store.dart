import 'package:flutter/foundation.dart';

enum Period {
  today('Hôm nay', 1),
  week('7 ngày', 7),
  month('30 ngày', 30);

  const Period(this.label, this.days);

  final String label;
  final int days;
}

enum StockState { out, low, slow, fine }

class Product {
  Product(
    this.name,
    this.category,
    this.unit,
    this.cost,
    this.price,
    this.stock,
    this.perDay, {
    required this.minimum,
    this.idleDays = 0,
  });

  final String name;
  final String category;
  final String unit;
  final int cost;
  final int price;
  int stock;

  /// Average number sold on a normal day.
  final double perDay;

  /// Below this number the shop should order again.
  final int minimum;

  /// Days since the last sale. 0 for goods that sell every day.
  final int idleDays;

  int get value => stock * cost;

  StockState get state {
    if (stock == 0) return StockState.out;
    if (idleDays >= 30) return StockState.slow;
    return stock < minimum ? StockState.low : StockState.fine;
  }
}

class Debt {
  Debt(this.customer, this.amount, this.days);

  final String customer;
  final int amount;
  final int days;
}

/// One bar of the chart: a day, or an hour of today.
class Bar {
  const Bar(this.label, this.revenue);

  final String label;
  final int revenue;
}

class Summary {
  const Summary({
    required this.revenue,
    required this.profit,
    required this.orders,
    required this.previousRevenue,
    required this.bars,
    required this.categories,
    required this.topProducts,
  });

  final int revenue;
  final int profit;
  final int orders;
  final int previousRevenue;
  final List<Bar> bars;
  final List<MapEntry<String, int>> categories;
  final List<MapEntry<Product, int>> topProducts;

  int get average => orders == 0 ? 0 : (revenue / orders).round();
  double get change => previousRevenue == 0 ? 0 : (revenue - previousRevenue) / previousRevenue;
}

/// The shop with made-up data. All figures come from the number of goods sold, so they always agree.
class Store extends ChangeNotifier {
  Store(this.today, this.products, this.debts);

  factory Store.sample(DateTime now) => Store(
    DateTime(now.year, now.month, now.day),
    [
      Product('Mì gói tôm chua cay', 'Mì, cháo, phở', 'gói', 3700, 4500, 34, 46, minimum: 90),
      Product('Phở bò ăn liền', 'Mì, cháo, phở', 'gói', 6800, 8500, 96, 14, minimum: 40),
      Product('Cháo thịt bằm', 'Mì, cháo, phở', 'gói', 4100, 5500, 0, 9, minimum: 30),
      Product('Bia lon 330 ml', 'Đồ uống', 'lon', 13800, 17000, 264, 38, minimum: 120),
      Product('Nước suối 500 ml', 'Đồ uống', 'chai', 3300, 5000, 210, 42, minimum: 100),
      Product('Cà phê sữa hòa tan', 'Đồ uống', 'hộp', 46000, 56000, 11, 4, minimum: 15),
      Product('Nước tăng lực', 'Đồ uống', 'lon', 8600, 12000, 148, 24, minimum: 60),
      Product('Sữa tươi hộp 180 ml', 'Sữa, trứng', 'hộp', 7100, 8500, 52, 33, minimum: 80),
      Product('Trứng gà', 'Sữa, trứng', 'vỉ 10', 27000, 33000, 18, 9, minimum: 12),
      Product('Sữa đặc lon', 'Sữa, trứng', 'lon', 21500, 26000, 46, 5, minimum: 20),
      Product('Gạo thơm', 'Gạo, gia vị', 'kg', 17500, 22000, 185, 16, minimum: 50),
      Product('Nước mắm 750 ml', 'Gạo, gia vị', 'chai', 39000, 48000, 27, 3, minimum: 12),
      Product('Dầu ăn 1 lít', 'Gạo, gia vị', 'chai', 43000, 52000, 7, 5, minimum: 15),
      Product('Đường trắng', 'Gạo, gia vị', 'kg', 20500, 25000, 38, 5, minimum: 15),
      Product('Nước giặt 3,6 kg', 'Đồ gia dụng', 'túi', 118000, 145000, 14, 1.3, minimum: 5),
      Product('Dầu gội 650 g', 'Đồ gia dụng', 'chai', 122000, 149000, 9, 0.8, minimum: 4),
      Product('Khăn giấy hộp', 'Đồ gia dụng', 'hộp', 16500, 23000, 44, 6, minimum: 20),
      Product('Bộ ly thủy tinh', 'Đồ gia dụng', 'bộ', 95000, 135000, 12, 0, minimum: 2, idleDays: 74),
      Product('Đèn pin sạc', 'Đồ gia dụng', 'cái', 82000, 120000, 9, 0, minimum: 2, idleDays: 51),
      Product('Bánh trung thu còn lại', 'Bánh kẹo', 'hộp', 165000, 240000, 6, 0, minimum: 0, idleDays: 88),
      Product('Bánh quy bơ', 'Bánh kẹo', 'hộp', 38000, 48000, 31, 4, minimum: 10),
      Product('Kẹo dẻo trái cây', 'Bánh kẹo', 'gói', 8200, 12000, 73, 9, minimum: 30),
    ],
    [
      Debt('Chú Bảy sửa xe', 640000, 21),
      Debt('Chị Lan quán cơm', 1250000, 12),
      Debt('Anh Hùng nhà số 8', 185000, 6),
      Debt('Bà Năm đầu hẻm', 320000, 34),
    ],
  );

  /// The sample day ends here, so the demo looks the same at any time of the day.
  static const closingHour = 17;
  static const openingHour = 6;
  static const _hours = [5, 9, 8, 5, 5, 8, 7, 4, 4, 6, 9];
  static const _wholeDay = 100;

  final DateTime today;
  final List<Product> products;
  final List<Debt> debts;

  /// Goods sold [daysAgo] days ago. Always the same for the same day.
  int sold(Product product, int daysAgo) {
    if (product.perDay == 0) return 0;
    final day = DateTime(today.year, today.month, today.day - daysAgo);
    final weekend = day.weekday >= 6 ? 1.28 : 1.0;
    final seed = (day.day * 7 + day.month * 13 + products.indexOf(product) * 29 + daysAgo * 5) % 31;
    final growth = 1.06 - daysAgo * 0.0025;
    return (product.perDay * weekend * growth * (0.78 + seed / 70)).round();
  }

  int _revenueOf(int daysAgo) => products.fold(0, (sum, p) => sum + sold(p, daysAgo) * p.price);

  int _share(int units) {
    final until = _hours.fold(0, (a, b) => a + b);
    return (units * until / _wholeDay).round();
  }

  int _units(Product product, Period period, {bool previous = false}) {
    if (period == Period.today) return _share(sold(product, previous ? 1 : 0));
    final start = previous ? period.days + 1 : 1;
    var sum = 0;
    for (var i = start; i < start + period.days; i++) {
      sum += sold(product, i);
    }
    return sum;
  }

  Summary summarize(Period period) {
    final units = {for (final p in products) p: _units(p, period)};
    final revenue = units.entries.fold(0, (sum, e) => sum + e.value * e.key.price);
    final profit = units.entries.fold(0, (sum, e) => sum + e.value * (e.key.price - e.key.cost));
    final previous = products.fold(0, (sum, p) => sum + _units(p, period, previous: true) * p.price);
    final categories = <String, int>{};
    units.forEach((p, n) => categories.update(p.category, (v) => v + n * p.price, ifAbsent: () => n * p.price));
    int descending(int a, int b) => b.compareTo(a);
    final top = units.entries.where((e) => e.value > 0).map((e) => MapEntry(e.key, e.value * e.key.price)).toList()
      ..sort((a, b) => descending(a.value, b.value));
    return Summary(
      revenue: revenue,
      profit: profit,
      orders: (revenue / 47000).round(),
      previousRevenue: previous,
      bars: period == Period.today ? _hourBars(revenue) : _dayBars(period.days),
      categories: categories.entries.toList()..sort((a, b) => descending(a.value, b.value)),
      topProducts: top.take(5).toList(),
    );
  }

  List<Bar> _dayBars(int days) => [
    for (var i = days; i >= 1; i--) Bar(_label(DateTime(today.year, today.month, today.day - i)), _revenueOf(i)),
  ];

  String _label(DateTime day) => '${day.day}/${day.month}';

  List<Bar> _hourBars(int revenue) {
    final total = _hours.fold(0, (a, b) => a + b);
    var left = revenue;
    return [
      for (var i = 0; i < _hours.length; i++)
        () {
          final part = i == _hours.length - 1 ? left : (revenue * _hours[i] / total).round();
          left -= part;
          return Bar('${openingHour + i}h', part);
        }(),
    ];
  }

  int get stockValue => products.fold(0, (sum, p) => sum + p.value);
  int get slowValue => withState(StockState.slow).fold(0, (sum, p) => sum + p.value);
  int get debtTotal => debts.fold(0, (sum, d) => sum + d.amount);
  Iterable<Product> withState(StockState state) => products.where((p) => p.state == state);
  int get toOrder => withState(StockState.out).length + withState(StockState.low).length;

  void restock(Product product, int amount) {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount', 'must be more than 0');
    product.stock += amount;
    notifyListeners();
  }

  void undoRestock(Product product, int amount) {
    product.stock -= amount;
    notifyListeners();
  }

  int settle(Debt debt) {
    final index = debts.indexOf(debt);
    debts.removeAt(index);
    notifyListeners();
    return index;
  }

  void undoSettle(Debt debt, int index) {
    debts.insert(index, debt);
    notifyListeners();
  }
}
