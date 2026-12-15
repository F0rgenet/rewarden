import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../domain/operation_fixture.dart';
import 'widgets/operation_tile.dart';

class OperationsHistoryScreen extends StatelessWidget {
  const OperationsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = historyOperations
        .where((operation) => operation.dateLabel.startsWith('Сегодня'))
        .toList();
    final yesterday = historyOperations
        .where((operation) => operation.dateLabel.startsWith('Вчера'))
        .toList();
    final earlier = historyOperations
        .where(
          (operation) =>
              !operation.dateLabel.startsWith('Сегодня') &&
              !operation.dateLabel.startsWith('Вчера'),
        )
        .toList();

    return ScreenScaffold(
      title: 'История операций',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section('Сегодня', today),
            _section('Вчера', yesterday),
            _section('Ранее', earlier),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  static Widget _section(String label, List<OperationFixture> operations) {
    if (operations.isEmpty) {
      return const SizedBox.shrink();
    }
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
