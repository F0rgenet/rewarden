import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class DonutSegment {
  const DonutSegment({
    required this.label,
    required this.fraction,
    required this.color,
  });

  final String label;
  final double fraction;
  final Color color;
}

const statsCategorySegments = [
  DonutSegment(label: 'Учёба', fraction: 0.4, color: AppColors.secondary),
  DonutSegment(label: 'Работа', fraction: 0.3, color: AppColors.primary),
  DonutSegment(label: 'Спорт', fraction: 0.2, color: AppColors.success),
  DonutSegment(label: 'Другое', fraction: 0.1, color: AppColors.textSecondary),
];

class CategoryDonut extends StatelessWidget {
  const CategoryDonut({super.key, required this.segments});

  final List<DonutSegment> segments;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: CustomPaint(painter: _DonutPainter(segments: segments)),
        ),
        const SizedBox(width: AppSpacing.xl),
        Expanded(
          child: Column(
            children: [
              for (final segment in segments)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: segment.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(segment.label, style: AppTypography.fieldValue),
                      const Spacer(),
                      Text(
                        '${(segment.fraction * 100).round()}%',
                        style: AppTypography.fieldValue.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.segments});

  final List<DonutSegment> segments;

  static const _gap = 0.05;
  static const _startAngle = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final stroke = radius * 0.32;
    final rect = Rect.fromCircle(center: center, radius: radius - stroke / 2);
    final sweepable = 2 * math.pi - segments.length * _gap;
    var cursor = _startAngle;

    for (final segment in segments) {
      final sweep = sweepable * segment.fraction;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = segment.color;
      canvas.drawArc(rect, cursor + _gap / 2, sweep, false, paint);
      cursor += sweep + _gap;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) => false;
}
