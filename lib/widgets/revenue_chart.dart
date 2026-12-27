import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/store.dart';
import '../format.dart';
import '../motion.dart';
import '../theme.dart';

/// Bars that show their value when the user taps or hovers over them.
class RevenueChart extends StatefulWidget {
  const RevenueChart({super.key, required this.bars});

  final List<Bar> bars;

  @override
  State<RevenueChart> createState() => _RevenueChartState();
}

class _RevenueChartState extends State<RevenueChart> {
  int? _selected;

  @override
  void didUpdateWidget(RevenueChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bars.length != widget.bars.length) _selected = null;
  }

  /// The bars grow one after the other, from left to right.
  double _grown(double time, int index) =>
      motionCurve.transform((time * 1.5 - index / widget.bars.length * .5).clamp(0, 1));

  @override
  Widget build(BuildContext context) {
    final bars = widget.bars;
    final highest = bars.map((b) => b.revenue).reduce(math.max);
    final best = bars.indexWhere((b) => b.revenue == highest);
    final shown = _selected ?? best;
    final every = bars.length <= 7 ? 1 : (bars.length / 6).ceil();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${bars[shown].label}  ',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              TextSpan(
                text: formatMoney(bars[shown].revenue),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (shown == best) const TextSpan(text: '  cao nhất'),
            ],
          ),
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 210,
          child: RepaintBoundary(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(bars.length),
              tween: Tween(begin: 0, end: 1),
              duration: motion(context, 700),
              builder: (context, time, _) => Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < bars.length; i++)
                    Expanded(
                      child: Semantics(
                        label: '${bars[i].label}: ${formatMoney(bars[i].revenue)}',
                        button: true,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          onEnter: (_) => setState(() => _selected = i),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _selected = i),
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: bars.length > 12 ? 1.5 : 4),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: highest == 0 ? 0 : bars[i].revenue / highest * _grown(time, i),
                                  widthFactor: 1,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: i == shown ? Palette.red : Palette.ink,
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 1, thickness: 1.5, color: Palette.ink),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: SizedBox(
            height: 20,
            child: LayoutBuilder(
              builder: (context, box) {
                final width = box.maxWidth / bars.length;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < bars.length; i += every)
                      Positioned(
                        left: (width * (i + .5) - 24).clamp(0, box.maxWidth - 48),
                        width: 48,
                        child: Text(bars[i].label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
