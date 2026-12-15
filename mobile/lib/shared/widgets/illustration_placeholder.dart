import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

enum PlaceholderArt { wallet, chest, generation }

class IllustrationPlaceholder extends StatelessWidget {
  const IllustrationPlaceholder({
    super.key,
    required this.art,
    this.size = 140,
  });

  final PlaceholderArt art;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (accent, deep, icon) = switch (art) {
      PlaceholderArt.wallet => (
        AppColors.primary,
        AppColors.goldDeep,
        Icons.account_balance_wallet_rounded,
      ),
      PlaceholderArt.chest => (
        AppColors.secondary,
        AppColors.gold,
        Icons.inventory_2_rounded,
      ),
      PlaceholderArt.generation => (
        AppColors.secondary,
        AppColors.gold,
        Icons.auto_awesome_rounded,
      ),
    };

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                accent.withValues(alpha: 0.35),
                accent.withValues(alpha: 0),
              ],
            ),
          ),
        ),
        Container(
          width: size * 0.62,
          height: size * 0.62,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [deep, accent],
            ),
          ),
          child: Icon(icon, size: size * 0.3, color: AppColors.textPrimary),
        ),
        Positioned(
          top: 0,
          right: size * 0.12,
          child: _sparkle(AppColors.gold, size * 0.16),
        ),
        Positioned(
          bottom: size * 0.08,
          left: size * 0.1,
          child: _sparkle(AppColors.textPrimary, size * 0.12),
        ),
      ],
    );
  }

  static Widget _sparkle(Color color, double size) {
    return Icon(Icons.star_rounded, size: size, color: color);
  }
}
