import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_messenger.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../data/agent_repository.dart';
import 'setting_row.dart';

/// Секция «ИИ-агент» в настройках: список ключей, создание, отзыв,
/// и готовый конфиг MCP для копирования.
class AgentKeysSection extends ConsumerWidget {
  const AgentKeysSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = ref.watch(agentTokensProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('ИИ-агент', style: AppTypography.subsectionTitle),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Персональный ключ для ИИ-ассистента: он сможет управлять твоими задачами и наградами от твоего имени. Ключ показывается один раз.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        tokens.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
          error: (error, stackTrace) => Text(
            'Не удалось загрузить ключи',
            style: AppTypography.caption.copyWith(color: AppColors.error),
          ),
          data: (items) => Column(
            children: [
              for (final token in items)
                SettingRow(
                  key: ValueKey(token.id),
                  icon: Icons.smart_toy_rounded,
                  iconColor: AppColors.secondary,
                  title: token.name,
                  value: _formatDate(token.createdAt),
                  trailing: GestureDetector(
                    onTap: () => _revoke(context, ref, token.id, token.name),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: AppColors.error,
                    ),
                  ),
                ),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Center(
                    child: Text(
                      'Ключей пока нет',
                      style: AppTypography.caption,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: SettingRow(
            icon: Icons.add_rounded,
            iconColor: AppColors.primary,
            title: 'Создать ключ агента',
            onTap: () => _createKey(context, ref),
          ),
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

  Future<void> _createKey(BuildContext context, WidgetRef ref) async {
    CreatedAgentKey? created;
    await showAppSheet(
      context: context,
      builder: (sheetContext) => _CreateKeySheet(
        onSave: (name) async {
          created = await ref.read(agentRepositoryProvider).create(name: name);
          ref.invalidate(agentTokensProvider);
        },
      ),
    );
    if (created != null && context.mounted) {
      showAppSheet(
        context: context,
        builder: (_) => _KeySheet(rawKey: created!.rawKey),
      );
    }
  }

  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) async {
    await ref.read(agentRepositoryProvider).revoke(id);
    ref.invalidate(agentTokensProvider);
    if (context.mounted) {
      showAppSnackBar('Ключ «$name» отозван');
    }
  }
}

class _CreateKeySheet extends ConsumerStatefulWidget {
  const _CreateKeySheet({required this.onSave});

  final Future<void> Function(String name) onSave;

  @override
  ConsumerState<_CreateKeySheet> createState() => _CreateKeySheetState();
}

class _CreateKeySheetState extends ConsumerState<_CreateKeySheet> {
  final _nameController = TextEditingController(text: 'Мой агент');
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave(_nameController.text.trim());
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
        const Text('Имя ключа агента', style: AppTypography.subsectionTitle),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(controller: _nameController, hint: 'Мой агент'),
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(
          label: _saving ? 'Создаём…' : 'Создать',
          onPressed: _save,
        ),
      ],
    );
  }
}

/// Показ сырого ключа один раз + готовый конфиг MCP для копирования.
class _KeySheet extends StatelessWidget {
  const _KeySheet({required this.rawKey});

  final String rawKey;

  @override
  Widget build(BuildContext context) {
    // npx сам скачает MCP-сервер — юзеру не нужен исходный проект
    final mcpConfig = JsonEncoder.withIndent('  ').convert({
      'mcpServers': {
        'rewarden': {
          'command': 'npx',
          'args': ['-y', 'rewarden-mcp@latest'],
          'env': {
            'REWARDEN_URL': 'https://mzjhaanzsijowseilooc.supabase.co',
            'REWARDEN_AGENT_KEY': rawKey,
          },
        },
      },
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Ключ агента создан!',
          style: AppTypography.screenTitle.copyWith(fontSize: 20),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Скопируй его сейчас — он показывается только один раз.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: SelectableText(
            rawKey,
            style: AppTypography.fieldValue.copyWith(
              color: AppColors.gold,
              fontFamily: 'monospace',
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            TextButton(
              onPressed: () => Clipboard.setData(ClipboardData(text: rawKey)),
              child: const Text('Копировать ключ', style: AppTypography.link),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        const Text('Конфиг MCP-ассистента:', style: AppTypography.fieldLabel),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: SelectableText(
            mcpConfig,
            style: AppTypography.caption.copyWith(
              fontFamily: 'monospace',
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            TextButton(
              onPressed: () =>
                  Clipboard.setData(ClipboardData(text: mcpConfig)),
              child: const Text('Копировать конфиг', style: AppTypography.link),
            ),
          ],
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
