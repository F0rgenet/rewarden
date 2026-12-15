import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../domain/operation.dart';
import 'controllers/wallet_controller.dart';
import 'widgets/operation_tile.dart';

class OperationsHistoryScreen extends ConsumerWidget {
  const OperationsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final operations = ref.watch(operationsProvider());

    return ScreenScaffold(
      title: 'История операций',
      child: operations.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stackTrace) => AppError(error),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('Операций пока нет', style: AppTypography.caption),
            );
          }

          final now = DateTime.now();
          final today = now.day;
          final yesterday = now.subtract(const Duration(days: 1)).day;

          String bucket(Operation op) {
            final created = op.createdAt;
            if (created.year == now.year && created.month == now.month) {
              if (created.day == today) {
                return 'Сегодня';
              }
              if (created.day == yesterday) {
                return 'Вчера';
              }
            }
            return 'Ранее';
          }

          final buckets = <String, List<Operation>>{};
          for (final operation in items) {
            buckets.putIfAbsent(bucket(operation), () => []).add(operation);
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final label in ['Сегодня', 'Вчера', 'Ранее'])
                  if (buckets[label] case final section?
                      when section.isNotEmpty)
                    _section(label, section),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget _section(String label, List<Operation> operations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.fieldLabel),
        const SizedBox(height: AppSpacing.sm),
        for (final operation in operations) OperationTile(operation: operation),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
