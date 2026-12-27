import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/store.dart';
import '../format.dart';
import '../motion.dart';
import '../theme.dart';

enum StockFilter {
  order('Cần nhập'),
  slow('Tồn lâu'),
  all('Tất cả');

  const StockFilter(this.label);

  final String label;

  bool accepts(Product product) => switch (this) {
    order => product.state == StockState.out || product.state == StockState.low,
    slow => product.state == StockState.slow,
    all => true,
  };
}

class StockList extends StatefulWidget {
  const StockList({super.key, required this.store});

  final Store store;

  @override
  State<StockList> createState() => _StockListState();
}

class _StockListState extends State<StockList> {
  StockFilter _filter = StockFilter.order;
  String _query = '';
  final _search = FocusNode();
  final _searchField = GlobalKey();

  @override
  void initState() {
    super.initState();
    _search.addListener(_showSearch);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Moves the field to the top of the screen, so the keyboard covers neither the field nor the first results.
  void _showSearch() {
    if (!_search.hasFocus || !hasScreenKeyboard(context)) return;
    Scrollable.ensureVisible(
      _searchField.currentContext!,
      alignment: .02,
      duration: motion(context, 300),
      curve: motionCurve,
    );
  }

  Future<void> _restock(Product product) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => _RestockDialog(product: product),
    );
    if (amount == null || !mounted) return;
    widget.store.restock(product, amount);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã nhập $amount ${product.unit} ${product.name}'),
          action: SnackBarAction(
            label: 'Hoàn tác',
            textColor: Palette.yellow,
            onPressed: () => widget.store.undoRestock(product, amount),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final query = withoutAccents(_query.trim());
    final shown =
        widget.store.products
            .where((p) => query.isEmpty ? _filter.accepts(p) : withoutAccents(p.name).contains(query))
            .toList()
          ..sort(
            (a, b) => _filter == StockFilter.order && query.isEmpty
                ? (a.stock / a.minimum).compareTo(b.stock / b.minimum)
                : b.value.compareTo(a.value),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final filter in StockFilter.values)
              ChoiceChip(
                key: Key('filter-${filter.name}'),
                label: Text('${filter.label} (${widget.store.products.where(filter.accepts).length})'),
                labelStyle: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _filter == filter && query.isEmpty ? Colors.white : Palette.ink,
                ),
                selected: _filter == filter && query.isEmpty,
                showCheckmark: false,
                selectedColor: Palette.ink,
                backgroundColor: Colors.white,
                side: const BorderSide(color: Palette.ink),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _filter = filter),
              ),
          ],
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: _searchField,
          child: TextField(
            key: const Key('search'),
            focusNode: _search,
            onChanged: (text) => setState(() => _query = text),
            decoration: const InputDecoration(hintText: 'Tìm mặt hàng', prefixIcon: Icon(Icons.search), isDense: true),
          ),
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              query.isEmpty ? 'Không có mặt hàng nào cần nhập.' : 'Không tìm thấy "${_query.trim()}".',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        AnimatedSize(
          duration: motion(context, 250),
          curve: motionCurve,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: motion(context, 250),
            switchInCurve: motionCurve,
            layoutBuilder: (current, previous) => current ?? const SizedBox(width: double.infinity),
            child: Column(
              key: ValueKey((_filter, query.isEmpty)),
              children: [
                for (final product in shown)
                  _StockRow(key: ValueKey(product), product: product, onRestock: () => _restock(product)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({super.key, required this.product, required this.onRestock});

  final Product product;
  final VoidCallback onRestock;

  @override
  Widget build(BuildContext context) {
    final (text, color) = switch (product.state) {
      StockState.out => ('Hết hàng', Palette.red),
      StockState.low => ('Sắp hết, nên có từ ${product.minimum}', Palette.red),
      StockState.slow => ('${product.idleDays} ngày chưa bán', Palette.blue),
      StockState.fine => ('Đủ hàng', Palette.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Palette.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${formatNumber(product.stock)} ${product.unit}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              Text(shortMoney(product.value), style: const TextStyle(fontSize: 14, color: Palette.muted)),
            ],
          ),
          const SizedBox(width: 4),
          IconButton(
            key: Key('restock-${product.name}'),
            tooltip: 'Nhập thêm ${product.name}',
            color: Palette.blue,
            onPressed: onRestock,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

class _RestockDialog extends StatefulWidget {
  const _RestockDialog({required this.product});

  final Product product;

  @override
  State<_RestockDialog> createState() => _RestockDialogState();
}

class _RestockDialogState extends State<_RestockDialog> {
  late final _amount = TextEditingController(
    text: '${(widget.product.minimum * 2 - widget.product.stock).clamp(1, 999)}',
  );
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final amount = int.tryParse(_amount.text) ?? 0;
    if (amount < 1) {
      setState(() => _error = 'Nhập số lớn hơn 0');
      return;
    }
    Navigator.pop(context, amount);
  }

  @override
  Widget build(BuildContext context) {
    final amount = int.tryParse(_amount.text) ?? 0;
    return AlertDialog(
      alignment: hasScreenKeyboard(context) ? Alignment.topCenter : Alignment.center,
      insetPadding: const EdgeInsets.all(20),
      title: Text('Nhập thêm ${widget.product.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('amount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(labelText: 'Số lượng (${widget.product.unit})', errorText: _error),
          ),
          const SizedBox(height: 12),
          Text('Tiền hàng: ${formatMoney(amount * widget.product.cost)}', style: const TextStyle(fontSize: 16)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Thôi')),
        FilledButton(key: const Key('save'), onPressed: _save, child: const Text('Nhập hàng')),
      ],
    );
  }
}
