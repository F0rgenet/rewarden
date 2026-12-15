import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

class AppError extends StatelessWidget {
  const AppError(
    this.error, {
    super.key,
    this.onRetry,
    this.showDetails = false,
  });

  final Object error;
  final VoidCallback? onRetry;
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 36,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Не удалось загрузить данные.\nПроверь подключение к интернету.',
              style: AppTypography.stubCaption,
              textAlign: TextAlign.center,
            ),
            if (showDetails) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                error.toString(),
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: onRetry,
                child: const Text('Повторить', style: AppTypography.link),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
