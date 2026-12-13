import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

class SectionPlaceholder extends StatelessWidget {
  const SectionPlaceholder({
    super.key,
    required this.icon,
    required this.title,
    required this.caption,
  });

  final IconData icon;
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 40, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text(title, style: AppTypography.stubTitle),
        const SizedBox(height: AppSpacing.sm),
        Text(
          caption,
          style: AppTypography.stubCaption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
