import 'dart:math';
import 'package:flutter/material.dart';

/// Gambar mirip kode QR untuk simulasi pembayaran (bukan QR sungguhan).
class QrPlaceholder extends StatelessWidget {
  final String seed;
  final double size;

  const QrPlaceholder({super.key, required this.seed, this.size = 200});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _QrPainter(seed),
    );
  }
}

class _QrPainter extends CustomPainter {
  final String seed;

  _QrPainter(this.seed);

  static const int n = 29;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / n;
    final dark = Paint()..color = const Color(0xFF111827);
    final light = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, light);

    final rnd = Random(seed.hashCode);
    bool inFinderZone(int x, int y) =>
        (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);

    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (inFinderZone(x, y)) continue;
        if (rnd.nextDouble() < 0.5) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell + 0.5, cell + 0.5),
            dark,
          );
        }
      }
    }

    void finder(int ox, int oy) {
      canvas.drawRect(
          Rect.fromLTWH(ox * cell, oy * cell, 7 * cell, 7 * cell), dark);
      canvas.drawRect(
          Rect.fromLTWH((ox + 1) * cell, (oy + 1) * cell, 5 * cell, 5 * cell),
          light);
      canvas.drawRect(
          Rect.fromLTWH((ox + 2) * cell, (oy + 2) * cell, 3 * cell, 3 * cell),
          dark);
    }

    finder(0, 0);
    finder(n - 7, 0);
    finder(0, n - 7);
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.seed != seed;
}