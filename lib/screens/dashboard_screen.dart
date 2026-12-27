import 'package:flutter/material.dart';

import '../data/auth.dart';
import '../data/store.dart';
import '../format.dart';
import '../motion.dart';
import '../theme.dart';
import '../widgets/revenue_chart.dart';
import '../widgets/stock_list.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.user, required this.store, required this.onLogout});

  final User user;
  final Store store;
  final VoidCallback onLogout;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Period _period = Period.week;

  void _settle(Debt debt) {
    final index = widget.store.settle(debt);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${debt.customer} đã trả ${formatMoney(debt.amount)}'),
          action: SnackBarAction(
            label: 'Hoàn tác',
            textColor: Palette.yellow,
            onPressed: () => widget.store.undoSettle(debt, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final summary = widget.store.summarize(_period);
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: Palette.yellow,
                  child: SafeArea(bottom: false, child: _Page(vertical: 20, child: _top(summary))),
                ),
                _Page(vertical: 32, child: _body(summary)),
                const _Page(
                  vertical: 20,
                  child: Text(
                    'Tên hàng, số tiền và khách trong bản này là dữ liệu mẫu.',
                    style: TextStyle(fontSize: 14, color: Palette.muted),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _top(Summary summary) {
    final store = widget.store;
    final up = summary.change >= 0;
    final percent = '${(summary.change.abs() * 100).toStringAsFixed(1).replaceAll('.', ',')}%';
    final before = _period == Period.today ? 'hôm qua cùng giờ' : '${_period.days} ngày trước đó';
    final headline = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<Period>(
          showSelectedIcon: false,
          segments: [for (final p in Period.values) ButtonSegment(value: p, label: Text(p.label))],
          selected: {_period},
          onSelectionChanged: (value) => setState(() => _period = value.first),
          style: SegmentedButton.styleFrom(
            minimumSize: const Size(64, 46),
            foregroundColor: Palette.ink,
            selectedForegroundColor: Colors.white,
            selectedBackgroundColor: Palette.ink,
            side: const BorderSide(color: Palette.ink, width: 1.5),
            textStyle: const TextStyle(fontFamily: 'BeVietnamPro', fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 24),
        const Text('Doanh thu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: summary.revenue.toDouble()),
            duration: motion(context, 600),
            curve: motionCurve,
            builder: (context, value, _) => Text(
              formatMoney(value),
              key: const Key('revenue'),
              semanticsLabel: formatMoney(summary.revenue),
              style: const TextStyle(
                fontSize: 52,
                height: 1.2,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${up ? 'Tăng' : 'Giảm'} $percent so với $before',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        if (_period == Period.today) const Text('Tính đến ${Store.closingHour}h', style: TextStyle(fontSize: 15)),
        const SizedBox(height: 24),
        Wrap(
          spacing: 32,
          runSpacing: 16,
          children: [
            _Figure('Lãi gộp', formatMoney(summary.profit)),
            _Figure('Số đơn', formatNumber(summary.orders)),
            _Figure('Trung bình một đơn', formatMoney(summary.average)),
          ],
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Chào ${widget.user.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  Text(formatDate(store.today), style: const TextStyle(fontSize: 15)),
                ],
              ),
            ),
            TextButton.icon(
              key: const Key('logout'),
              onPressed: widget.onLogout,
              style: TextButton.styleFrom(foregroundColor: Palette.ink, minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.logout, size: 20),
              label: const Text('Đăng xuất', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _Columns(
          left: headline,
          right: RevenueChart(bars: summary.bars),
          leftFlex: 5,
          rightFlex: 6,
        ),
      ],
    );
  }

  Widget _body(Summary summary) {
    final store = widget.store;
    final stock = _Section(
      title: 'Hàng tồn kho',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 32,
            runSpacing: 12,
            children: [
              _Figure('Vốn trong kho', formatMoney(store.stockValue)),
              _Figure('Vốn nằm ở hàng tồn lâu', formatMoney(store.slowValue), color: Palette.blue),
              _Figure('Mặt hàng cần nhập', '${store.toOrder}', color: Palette.red),
            ],
          ),
          const SizedBox(height: 20),
          StockList(store: store),
        ],
      ),
    );
    final sides = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(
          title: 'Bán chạy nhất',
          child: _Ranking([for (final e in summary.topProducts) (e.key.name, e.value)], Palette.red),
        ),
        const SizedBox(height: 36),
        _Section(
          title: 'Doanh thu theo nhóm hàng',
          child: _Ranking([for (final e in summary.categories) (e.key, e.value)], Palette.ink),
        ),
      ],
    );
    final debts = _Section(
      title: 'Khách ghi sổ',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            store.debts.isEmpty ? 'Không ai còn nợ.' : 'Còn phải thu ${formatMoney(store.debtTotal)}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (final debt in store.debts)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Palette.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(debt.customer, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        Text(
                          '${debt.days} ngày',
                          style: TextStyle(fontSize: 14, color: debt.days > 30 ? Palette.red : Palette.muted),
                        ),
                      ],
                    ),
                  ),
                  Text(formatMoney(debt.amount), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 4),
                  TextButton(
                    key: Key('settle-${debt.customer}'),
                    style: TextButton.styleFrom(foregroundColor: Palette.blue, minimumSize: const Size(48, 48)),
                    onPressed: () => _settle(debt),
                    child: const Text('Đã trả', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [stock, const SizedBox(height: 36), debts],
    );
    return _Columns(left: main, right: sides, leftFlex: 6, rightFlex: 5);
  }
}

/// Centers the content and keeps a gutter on small screens.
class _Page extends StatelessWidget {
  const _Page({required this.child, required this.vertical});

  final Widget child;
  final double vertical;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1200),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width < 600 ? 16 : 32, vertical: vertical),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

/// Two columns on a wide screen, one below the other on a phone.
class _Columns extends StatelessWidget {
  const _Columns({required this.left, required this.right, required this.leftFlex, required this.rightFlex});

  final Widget left;
  final Widget right;
  final int leftFlex;
  final int rightFlex;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < 820
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [left, const SizedBox(height: 32), right])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: leftFlex, child: left),
              const SizedBox(width: 56),
              Expanded(flex: rightFlex, child: right),
            ],
          ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: const TextStyle(fontSize: 26, height: 1.2, fontWeight: FontWeight.w700)),
      ),
      const SizedBox(height: 16),
      child,
    ],
  );
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value, {this.color = Palette.ink});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 15)),
      Text(
        value,
        style: TextStyle(fontSize: 22, height: 1.35, fontWeight: FontWeight.w700, color: color),
      ),
    ],
  );
}

class _Ranking extends StatelessWidget {
  const _Ranking(this.rows, this.color);

  final List<(String, int)> rows;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (name, value) in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(name, style: const TextStyle(fontSize: 16))),
                  const SizedBox(width: 12),
                  Text(formatMoney(value), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 5),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: rows.first.$2 == 0 ? 0 : value / rows.first.$2),
                duration: motion(context, 600),
                curve: motionCurve,
                builder: (context, width, bar) => FractionallySizedBox(widthFactor: width, child: bar),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
