import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/section_placeholder.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Кошелёк', style: AppTypography.screenTitle),
              Expanded(
                child: SectionPlaceholder(
                  icon: Icons.wallet_outlined,
                  title: 'Кошелёк',
                  caption: 'Скоро здесь появится\nконвертация монет и расходы',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
