import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../data/auth_repository.dart';

class AuthForgotPasswordScreen extends ConsumerStatefulWidget {
  const AuthForgotPasswordScreen({super.key});

  @override
  ConsumerState<AuthForgotPasswordScreen> createState() =>
      _AuthForgotPasswordScreenState();
}

class _AuthForgotPasswordScreenState
    extends ConsumerState<AuthForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _sent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) {
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(email: _emailController.text.trim());
      if (!mounted) {
        return;
      }
      setState(() {
        _sent = true;
        _loading = false;
      });
    } on AppAuthException catch (error) {
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: 'Восстановление',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Отправим письмо со ссылкой\nдля восстановления пароля',
              style: AppTypography.stubCaption,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: 'Email',
              hint: 'you@example.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _error!,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
            if (_sent) ...[
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Письмо отправлено — проверь почту',
                style: AppTypography.fieldValue,
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: _loading ? 'Отправляем…' : 'Восстановить пароль',
              onPressed: _sent ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
