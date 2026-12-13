import 'package:material_ui/material_ui.dart';

class DenBanner extends StatelessWidget {
  const DenBanner({super.key, this.height = 288});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        SizedBox(height: height + _glowExtent, width: double.infinity),
        const Positioned.fill(child: _DenGlow()),
        Image.asset(
          'assets/images/den_main.png',
          height: height,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      ],
    );
  }
}

const _glowExtent = 36.0;

class _DenGlow extends StatelessWidget {
  const _DenGlow();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: _DenGlowPainter());
  }
}

class _DenGlowPainter extends CustomPainter {
  const _DenGlowPainter();

  static const _purple = Color(0xFF9563D9);
  static const _violet = Color(0xFFA96BF0);
  static const _magenta = Color(0xFFCE5BD0);
  static const _orange = Color(0xFFFF884B);

  @override
  void paint(Canvas canvas, Size size) {
    void paintGlow(
      Offset centerFactor,
      Offset radius,
      Color color,
      double alpha,
    ) {
      final rect = Rect.fromCenter(
        center: Offset(
          centerFactor.dx * size.width,
          centerFactor.dy * size.height,
        ),
        width: radius.dx * 2,
        height: radius.dy * 2,
      );
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: alpha * 0.35),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.5, 1],
        ).createShader(rect);
      canvas.drawOval(rect, paint);
    }

    final w = size.width;
    final h = size.height;

    paintGlow(
      const Offset(0.5, 0.34),
      Offset(w * 0.46, h * 0.42),
      _purple,
      0.5,
    );
    paintGlow(const Offset(0.3, 0.2), Offset(w * 0.3, h * 0.26), _violet, 0.35);
    paintGlow(
      const Offset(0.72, 0.22),
      Offset(w * 0.28, h * 0.24),
      _magenta,
      0.3,
    );
    paintGlow(const Offset(0.3, 0.8), Offset(w * 0.34, h * 0.3), _orange, 0.42);
    paintGlow(
      const Offset(0.7, 0.78),
      Offset(w * 0.32, h * 0.28),
      _magenta,
      0.3,
    );
    paintGlow(
      const Offset(0.5, 0.92),
      Offset(w * 0.45, h * 0.18),
      _orange,
      0.22,
    );
  }

  @override
  bool shouldRepaint(_DenGlowPainter oldDelegate) => false;
}
