import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';
import '../data/auth_repository.dart';

class AuthRegisterScreen extends ConsumerStatefulWidget {
  const AuthRegisterScreen({super.key});

  @override
  ConsumerState<AuthRegisterScreen> createState() => _AuthRegisterScreenState();
}

class _AuthRegisterScreenState extends ConsumerState<AuthRegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) {
      return;
    }
    final password = _passwordController.text;
    if (password.length < 6) {
      setState(() => _error = 'Пароль должен быть минимум 6 символов');
      return;
    }

    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final hasSession = await ref
          .read(authRepositoryProvider)
          .signUp(
            email: _emailController.text.trim(),
            password: password,
            displayName: _nameController.text.trim(),
          );
      if (!mounted) {
        return;
      }
      if (hasSession) {
        context.go('/home');
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.surfaceHigh,
          content: Text(
            'Мы отправили письмо с подтверждением — перейди по ссылке и войди',
            style: AppTypography.fieldValue,
          ),
        ),
      );
      context.pushReplacement('/auth/login');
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
      title: 'Регистрация',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: 'Имя',
              hint: 'Павел',
              controller: _nameController,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Email',
              hint: 'you@example.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Пароль',
              hint: 'Минимум 6 символов',
              controller: _passwordController,
              obscureText: true,
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _error!,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: _loading ? 'Создаём аккаунт…' : 'Создать аккаунт',
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Center(
              child: GestureDetector(
                onTap: _loading
                    ? null
                    : () => context.pushReplacement('/auth/login'),
                child: const Text.rich(
                  TextSpan(
                    text: 'Уже есть аккаунт? ',
                    style: AppTypography.caption,
                    children: [
                      TextSpan(text: 'Войти', style: AppTypography.link),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
