import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Глобальный ключ для снекбаров из мест без BuildContext (контроллеры).
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void showAppSnackBar(String message, {bool error = false}) {
  scaffoldMessengerKey.currentState?.showSnackBar(
    SnackBar(
      backgroundColor: error ? AppColors.error : AppColors.successDeep,
      content: Text(message, style: AppTypography.fieldValue),
    ),
  );
}
