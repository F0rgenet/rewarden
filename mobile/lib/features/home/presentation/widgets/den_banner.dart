import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

class DenBanner extends StatelessWidget {
  const DenBanner({super.key, this.height = 256});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        SizedBox(
          height: height + _glowTop + _glowBottom,
          width: double.infinity,
        ),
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

const _glowTop = 40.0;
const _glowBottom = 16.0;

class _DenGlow extends StatelessWidget {
  const _DenGlow();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: _DenGlowPainter());
  }
}

/// Paints colored blobs into a blurred layer so they merge into a smooth
/// nebula-like glow, matching the mockup aura around Den.
class _DenGlowPainter extends CustomPainter {
  const _DenGlowPainter();

  static const _deepPurple = Color(0xFF7C3FD0);
  static const _purple = Color(0xFF9563D9);
  static const _violet = Color(0xFFA05BE8);
  static const _brightViolet = Color(0xFFB878F0);
  static const _pink = Color(0xFFD26AE0);
  static const _magenta = Color(0xFFD14BC8);
  static const _orange = Color(0xFFFF7E3B);

  @override
  void paint(Canvas canvas, Size size) {
    final layerPaint = Paint()
      ..imageFilter = ui.ImageFilter.blur(
        sigmaX: _blurSigma,
        sigmaY: _blurSigma,
        tileMode: ui.TileMode.decal,
      );
    final bounds = Offset.zero & size;
    canvas.saveLayer(bounds, layerPaint);

    void blob(double cx, double cy, double rx, double ry, Color color) {
      final rect = Rect.fromCenter(
        center: Offset(cx * size.width, cy * size.height),
        width: rx * 2 * size.width,
        height: ry * 2 * size.height,
      );
      canvas.drawOval(rect, Paint()..color = color);
    }

    blob(0.5, 0.42, 0.36, 0.26, _deepPurple.withValues(alpha: 0.42));
    blob(0.48, 0.38, 0.28, 0.22, _purple.withValues(alpha: 0.45));
    blob(0.5, 0.34, 0.2, 0.16, _brightViolet.withValues(alpha: 0.55));
    blob(0.66, 0.42, 0.17, 0.14, _pink.withValues(alpha: 0.42));
    blob(0.32, 0.46, 0.17, 0.14, _violet.withValues(alpha: 0.38));
    blob(0.3, 0.76, 0.24, 0.18, _orange.withValues(alpha: 0.5));
    blob(0.5, 0.88, 0.34, 0.12, _orange.withValues(alpha: 0.32));
    blob(0.7, 0.68, 0.2, 0.16, _magenta.withValues(alpha: 0.4));

    canvas.restore();
  }

  static const _blurSigma = 24.0;

  @override
  bool shouldRepaint(_DenGlowPainter oldDelegate) => false;
}
