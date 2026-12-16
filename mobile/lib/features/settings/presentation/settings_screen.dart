import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../../auth/data/auth_repository.dart';
import '../data/profile_repository.dart';
import 'controllers/profile_controller.dart';
import 'widgets/agent_keys_section.dart';
import 'widgets/setting_row.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return ScreenScaffold(
      title: 'Настройки',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            profile.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
              error: (error, stackTrace) => AppError(error),
              data: (profileData) => _ProfileCard(
                name: profileData.displayName,
                onTap: () => showAppSheet(
                  context: context,
                  builder: (_) => _ProfileSheet(
                    initialName: profileData.displayName,
                    onSave: (name) async {
                      await ref
                          .read(profileRepositoryProvider)
                          .update(displayName: name);
                      ref.invalidate(profileProvider);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _RowsContainer(
              children: [
                SettingRow(
                  icon: Icons.schedule_rounded,
                  iconColor: AppColors.secondary,
                  title: 'Часовой пояс',
                  value: profile.asData?.value.timezone ?? 'Europe/Moscow',
                  onTap: profile.asData == null
                      ? null
                      : () => showAppSheet(
                          context: context,
                          builder: (_) => _TimezoneSheet(
                            current: profile.asData!.value.timezone,
                            onSelect: (timezone) async {
                              await ref
                                  .read(profileRepositoryProvider)
                                  .update(timezone: timezone);
                              ref.invalidate(profileProvider);
                            },
                          ),
                        ),
                ),
                if (profile.asData != null)
                  SettingRow(
                    icon: Icons.notifications_rounded,
                    iconColor: AppColors.success,
                    title: 'Уведомления',
                    trailing: SwitchToggle(
                      value: profile.asData!.value.notificationsEnabled,
                      onChanged: (value) async {
                        await ref
                            .read(profileRepositoryProvider)
                            .update(notificationsEnabled: value);
                        ref.invalidate(profileProvider);
                      },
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
            const SizedBox(height: AppSpacing.xl),
            AgentKeysSection(),
            const SizedBox(height: AppSpacing.md),
            _RowsContainer(
              children: [
                SettingRow(
                  icon: Icons.logout_rounded,
                  iconColor: AppColors.error,
                  title: 'Выйти из аккаунта',
                  onTap: () => _logout(context, ref),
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
            const Center(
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

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authRepositoryProvider).signOut();
    if (context.mounted) {
      context.go('/auth/login');
    }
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
                  'assets/images/den_avatar.jpg',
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

class _TimezoneSheet extends StatelessWidget {
  const _TimezoneSheet({required this.current, required this.onSelect});

  final String current;
  final Future<void> Function(String timezone) onSelect;

  static const _zones = [
    'UTC',
    'Europe/Kaliningrad',
    'Europe/Moscow',
    'Europe/Samara',
    'Asia/Yekaterinburg',
    'Asia/Omsk',
    'Asia/Novosibirsk',
    'Asia/Krasnoyarsk',
    'Asia/Irkutsk',
    'Asia/Yakutsk',
    'Asia/Vladivostok',
  ];

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _zones.length,
        itemBuilder: (context, index) {
          final zone = _zones[index];
          final selected = zone == current;
          return ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            visualDensity: VisualDensity.compact,
            title: Text(
              zone,
              style: AppTypography.fieldValue.copyWith(
                color: selected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            trailing: selected
                ? const Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: AppColors.primary,
                  )
                : null,
            onTap: () async {
              Navigator.of(context).pop();
              await onSelect(zone);
            },
          );
        },
      ),
    );
  }
}

class _ProfileSheet extends ConsumerStatefulWidget {
  const _ProfileSheet({required this.initialName, required this.onSave});

  final String initialName;
  final Future<void> Function(String name) onSave;

  @override
  ConsumerState<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends ConsumerState<_ProfileSheet> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.initialName,
  );

  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave(name);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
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
          label: _saving ? 'Сохраняем…' : 'Сохранить',
          onPressed: _save,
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
