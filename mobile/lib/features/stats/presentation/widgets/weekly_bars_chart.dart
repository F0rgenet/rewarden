import 'dart:math' show max;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';

class BarData {
  const BarData(this.label, this.value, {this.isHighlighted = false});

  final String label;
  final int value;
  final bool isHighlighted;
}

class WeeklyBarsChart extends StatelessWidget {
  const WeeklyBarsChart({super.key, required this.bars});

  final List<BarData> bars;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.fromHeight(150),
      painter: _BarsPainter(bars: bars),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({required this.bars});

  final List<BarData> bars;

  @override
  void paint(Canvas canvas, Size size) {
    final maxValue = bars.map((bar) => bar.value).reduce(max).toDouble();
    final slotWidth = size.width / bars.length;
    final barWidth = slotWidth * 0.42;
    final cornerRadius = Radius.circular(barWidth / 2);

    for (final (index, bar) in bars.indexed) {
      final barHeight = 12 + (size.height - 12) * bar.value / maxValue;
      final rect = Rect.fromLTWH(
        slotWidth * index + (slotWidth - barWidth) / 2,
        size.height - barHeight,
        barWidth,
        barHeight,
      );
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: bar.isHighlighted
              ? [const Color(0xFFA96BF0), const Color(0xFF8B4FD9)]
              : const [Color(0xFFFF9A4E), Color(0xFFFF7E3B)],
        ).createShader(rect);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: cornerRadius,
          topRight: cornerRadius,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter oldDelegate) => false;
}

class BarLabels extends StatelessWidget {
  const BarLabels({super.key, required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final label in labels)
          Expanded(
            child: Center(child: Text(label, style: AppTypography.caption)),
          ),
      ],
    );
  }
}
