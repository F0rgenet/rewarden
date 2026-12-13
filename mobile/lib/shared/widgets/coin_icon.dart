import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CoinPainter(),
    );
  }
}

class _CoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = size.center(Offset.zero);
    final radius = size.width / 2;

    final face = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.goldLight, AppColors.gold],
      ).createShader(rect);
    canvas.drawCircle(center, radius, face);

    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.22
      ..color = AppColors.goldRim;
    canvas.drawCircle(center, radius - rim.strokeWidth / 2, rim);

    final inner = Paint()
      ..shader = AppColors.goldGradient.createShader(rect)
      ..color = AppColors.goldDeep
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
    canvas.drawCircle(center, radius * 0.55, inner);

    final highlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.14
      ..strokeCap = StrokeCap.round
      ..color = AppColors.onPrimary.withValues(alpha: 0.55);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.68),
      3.5,
      1.1,
      false,
      highlight,
    );
  }

  @override
  bool shouldRepaint(_CoinPainter oldDelegate) => false;
}
