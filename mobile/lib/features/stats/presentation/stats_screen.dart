import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/section_placeholder.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Статистика', style: AppTypography.screenTitle),
              Expanded(
                child: SectionPlaceholder(
                  icon: Icons.bar_chart_rounded,
                  title: 'Статистика',
                  caption: 'Скоро здесь появится\nактивность и серии дней',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
