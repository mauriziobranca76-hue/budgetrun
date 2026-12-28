import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Una fetta del grafico: nome, importo in centesimi e colore.
class PieSlice {
  const PieSlice(this.label, this.cents, this.color);
  final String label;
  final int cents;
  final Color color;
}

/// Grafico a ciambella delle spese: mostra a colpo d'occhio dove va la maggior parte dei soldi.
class SpendingPie extends StatelessWidget {
  const SpendingPie({super.key, required this.slices, required this.format});

  final List<PieSlice> slices;
  final String Function(int cents) format;

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<int>(0, (s, e) => s + e.cents);
    if (total <= 0) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    // Compatto: ciambella a sinistra e legenda a destra, così sta fisso in alto senza rubare la lista.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      child: Row(
        children: [
          SizedBox(
            height: 104,
            width: 104,
            child: CustomPaint(
              painter: _PiePainter(
                slices,
                total,
                Theme.of(context).colorScheme.surface,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Uscite', style: text.bodySmall),
                    SizedBox(
                      width: 62,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          format(total),
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final s in slices)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: s.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.label,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall,
                          ),
                        ),
                        Text(
                          '${(s.cents * 100 / total).toStringAsFixed(s.cents * 100 / total < 10 ? 1 : 0).replaceAll('.', ',')}%',
                          style: text.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.slices, this.total, this.gap);
  final List<PieSlice> slices;
  final int total;
  final Color gap;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    var start = -math.pi / 2;
    for (final s in slices) {
      final sweep = 2 * math.pi * s.cents / total;
      paint.color = s.color;
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
    // Sottili stacchi tra una fetta e l'altra.
    paint
      ..color = gap
      ..strokeWidth = 2;
    start = -math.pi / 2;
    for (final s in slices) {
      final r = rect.width / 2, c = rect.center;
      final a = start;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * (r - stroke / 2),
        c + Offset(math.cos(a), math.sin(a)) * (r + stroke / 2),
        paint,
      );
      start += 2 * math.pi * s.cents / total;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) =>
      old.slices != slices || old.total != total || old.gap != gap;
}
