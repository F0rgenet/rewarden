import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import 'widgets/setting_row.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: 'Настройки',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileCard(
              name: 'Павел',
              onTap: () => showAppSheet(
                context: context,
                builder: (_) => const _ProfileSheet(name: 'Павел'),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _RowsContainer(
              children: [
                SettingRow(
                  icon: Icons.schedule_rounded,
                  iconColor: AppColors.secondary,
                  title: 'Часовой пояс',
                  value: 'UTC+3',
                  onTap: () {},
                ),
                SettingRow(
                  icon: Icons.currency_exchange_rounded,
                  iconColor: AppColors.gold,
                  title: 'Курс конвертации',
                  value: '10 монет = 1 \u20BD',
                  onTap: () {},
                ),
                SettingRow(
                  icon: Icons.notifications_rounded,
                  iconColor: AppColors.success,
                  title: 'Уведомления',
                  trailing: SwitchToggle(
                    value: _notifications,
                    onChanged: (value) =>
                        setState(() => _notifications = value),
                  ),
                ),
                SettingRow(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppColors.primary,
                  title: 'О приложении',
                  onTap: () => showAppSheet(
                    context: context,
                    builder: (_) => const _AboutSheet(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _RowsContainer(
              children: [
                SettingRow(
                  icon: Icons.logout_rounded,
                  iconColor: AppColors.error,
                  title: 'Выйти из аккаунта',
                  onTap: () => context.push('/auth/login'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _RowsContainer(
              children: [
                SettingRow(
                  icon: Icons.delete_forever_rounded,
                  iconColor: AppColors.error,
                  title: 'Удалить аккаунт и данные',
                  onTap: () => _confirmAccountDeletion(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            Center(
              child: Text(
                'Rewarden · версия 0.1.0',
                style: AppTypography.caption,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAccountDeletion(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Удалить аккаунт?', style: AppTypography.stubTitle),
        content: const Text(
          'Будут удалены все задачи, награды, операции и серия дней. '
          'Действие нельзя отменить.',
          style: AppTypography.stubCaption,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Отмена',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Удалить',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RowsContainer extends StatelessWidget {
  const _RowsContainer({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/images/den_main.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTypography.subsectionTitle),
                  const SizedBox(height: 2),
                  const Text(
                    'Пользователь Rewarden',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSheet extends StatefulWidget {
  const _ProfileSheet({required this.name});

  final String name;

  @override
  State<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<_ProfileSheet> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.name,
  );

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Имя пользователя', style: AppTypography.subsectionTitle),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(controller: _nameController, hint: 'Павел'),
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(
          label: 'Сохранить',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _AboutSheet extends StatelessWidget {
  const _AboutSheet();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ClipOval(
            child: Image.asset(
              'assets/images/den_main.png',
              width: 72,
              height: 72,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Center(child: Text('Rewarden', style: AppTypography.screenTitle)),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Минималистичный трекер задач с игровой экономикой. '
          'Выполняй задачи, копи монеты, награждай себя.',
          style: AppTypography.stubCaption,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Понятно',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
