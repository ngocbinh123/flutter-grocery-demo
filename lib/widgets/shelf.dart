import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// The front of a small grocery shop: awning, shelves and goods. Light comes from the left.
class ShelfPicture extends StatelessWidget {
  const ShelfPicture({super.key});

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(painter: _ShelfPainter(), child: SizedBox.expand()),
    ),
  );
}

class _ShelfPainter extends CustomPainter {
  const _ShelfPainter();

  static const _wood = Color(0xFF9A4B1E), _woodDark = Color(0xFF6E3212), _cream = Color(0xFFFFF7E0);
  static const _goods = [
    Palette.red,
    Palette.blue,
    Color(0xFFF07A1A),
    Color(0xFF1E8A4C),
    Color(0xFFF7F3EA),
    Color(0xFFE85D8A),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()..isAntiAlias = true;
    void box(Rect rect, Color color, [double radius = 0]) =>
        canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), paint..color = color);
    box(Offset.zero & size, Palette.yellow);

    final awning = math.min(size.height * .2, 120.0);
    final unit = math.min(size.width / 7, size.height / 5.2).clamp(38.0, 96.0);
    final shelfHeight = unit * 1.62;
    var y = awning + unit * 1.75, row = 0;
    while (y - unit * 1.4 < size.height) {
      _row(canvas, box, paint, size.width, y, unit, row);
      box(Rect.fromLTWH(0, y, size.width, unit * .13), _wood);
      box(Rect.fromLTWH(0, y + unit * .13, size.width, unit * .07), _woodDark);
      canvas.drawRect(Rect.fromLTWH(0, y + unit * .2, size.width, unit * .12), paint..color = const Color(0x22000000));
      y += shelfHeight;
      row++;
    }

    final stripe = math.max(size.width / (size.width / 62).ceil(), 30.0);
    canvas.drawRect(Rect.fromLTWH(0, awning * .8, size.width, awning * .42), paint..color = const Color(0x1F000000));
    for (var i = 0; i * stripe < size.width; i++) {
      final color = i.isEven ? Palette.red : _cream;
      canvas.drawRect(Rect.fromLTWH(i * stripe, 0, stripe + .5, awning * .8), paint..color = color);
      canvas.drawArc(
        Rect.fromLTWH(i * stripe, awning * .8 - stripe / 2, stripe, stripe),
        0,
        math.pi,
        true,
        paint..color = color,
      );
    }
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, awning * .12), paint..color = const Color(0x26000000));
  }

  void _row(
    Canvas canvas,
    void Function(Rect, Color, [double]) box,
    Paint paint,
    double width,
    double y,
    double u,
    int row,
  ) {
    var x = u * .3 - (row.isOdd ? u * .45 : 0), i = row * 3;
    while (x < width) {
      final color = _goods[(i * 5 + row) % _goods.length];
      final label = color == _goods[4] ? Palette.blue : _cream;
      switch ((i + row) % 5) {
        case 0: // fish sauce
          box(Rect.fromLTWH(x + u * .13, y - u * 1.28, u * .18, u * .3), Palette.red, 3);
          box(Rect.fromLTWH(x, y - u * 1.02, u * .44, u * 1.02), const Color(0xFF8C3B12), u * .1);
          box(Rect.fromLTWH(x + u * .3, y - u * .95, u * .1, u * .9), const Color(0x33000000), 4);
          box(Rect.fromLTWH(x, y - u * .68, u * .44, u * .4), _cream);
          box(Rect.fromLTWH(x + u * .1, y - u * .56, u * .24, u * .14), Palette.red, 2);
          x += u * .56;
        case 1: // instant noodles
          final w = u * .92, h = u * .74;
          box(Rect.fromLTWH(x, y - h, w, h), color, 3);
          box(Rect.fromLTWH(x, y - h, w, h * .1), const Color(0x44FFFFFF));
          box(Rect.fromLTWH(x, y - h * .1, w, h * .1), const Color(0x33000000));
          canvas.drawOval(Rect.fromLTWH(x + w * .22, y - h * .72, w * .56, h * .46), paint..color = label);
          canvas.save();
          canvas.clipPath(Path()..addOval(Rect.fromLTWH(x + w * .29, y - h * .66, w * .42, h * .34)));
          final noodle = Paint()
            ..color = const Color(0xFFF2A91F)
            ..style = PaintingStyle.stroke
            ..strokeWidth = u * .035;
          for (var k = 0; k < 6; k++) {
            canvas.drawArc(
              Rect.fromLTWH(x + w * (.2 + k * .09), y - h * .7, w * .16, h * .4),
              0,
              math.pi * 2,
              false,
              noodle,
            );
          }
          canvas.restore();
          x += w + u * .1;
        case 2: // cans, two high
          for (var k = 0; k < 2; k++) {
            final top = y - u * .56 * (k + 1);
            box(Rect.fromLTWH(x, top, u * .4, u * .55), color, 4);
            box(Rect.fromLTWH(x + u * .28, top, u * .12, u * .55), const Color(0x30000000), 4);
            box(Rect.fromLTWH(x + u * .02, top, u * .36, u * .05), const Color(0xFFD9DCE0), 2);
            box(Rect.fromLTWH(x + u * .06, top + u * .2, u * .22, u * .16), label, 2);
          }
          x += u * .5;
        case 3: // milk carton
          final body = y - u * .84;
          box(Rect.fromLTWH(x, body, u * .56, u * .84), const Color(0xFFF7F3EA));
          box(Rect.fromLTWH(x + u * .42, body, u * .14, u * .84), const Color(0x1F000000));
          box(Rect.fromLTWH(x, y - u * .42, u * .56, u * .3), Palette.blue);
          canvas.drawPath(
            Path()
              ..moveTo(x, body)
              ..lineTo(x + u * .12, body - u * .22)
              ..lineTo(x + u * .44, body - u * .22)
              ..lineTo(x + u * .56, body)
              ..close(),
            paint..color = Palette.blue,
          );
          box(Rect.fromLTWH(x + u * .1, body - u * .3, u * .36, u * .1), const Color(0xFF0F3F8A), 2);
          x += u * .68;
        default: // jar of sweets
          box(Rect.fromLTWH(x + u * .08, y - u * .9, u * .54, u * .14), Palette.red, 4);
          box(Rect.fromLTWH(x, y - u * .77, u * .7, u * .77), const Color(0xCCFFFFFF), u * .1);
          for (var k = 0; k < 14; k++) {
            canvas.drawCircle(
              Offset(x + u * (.12 + (k % 5) * .115), y - u * (.09 + (k ~/ 5) * .17)),
              u * .065,
              paint..color = _goods[(k * 5 + i) % 4],
            );
          }
          box(Rect.fromLTWH(x + u * .07, y - u * .7, u * .06, u * .55), const Color(0xAAFFFFFF), 4);
          x += u * .82;
      }
      i++;
    }
  }

  @override
  bool shouldRepaint(_ShelfPainter oldDelegate) => false;
}
