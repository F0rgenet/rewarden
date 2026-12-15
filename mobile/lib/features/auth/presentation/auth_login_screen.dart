import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';

class AuthLoginScreen extends ConsumerStatefulWidget {
  const AuthLoginScreen({super.key});

  @override
  ConsumerState<AuthLoginScreen> createState() => _AuthLoginScreenState();
}

class _AuthLoginScreenState extends ConsumerState<AuthLoginScreen> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: 'Вход',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                'assets/images/den_main.png',
                height: 150,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const AppTextField(
              label: 'Email',
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Пароль',
              hint: '••••••••',
              obscureText: _obscure,
              suffix: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            GestureDetector(
              onTap: () => context.push('/auth/forgot'),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text('Забыли пароль?', style: AppTypography.link),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(label: 'Войти', onPressed: () => context.go('/home')),
            const SizedBox(height: AppSpacing.xxl),
            Center(
              child: GestureDetector(
                onTap: () => context.pushReplacement('/auth/register'),
                child: const Text.rich(
                  TextSpan(
                    text: 'Нет аккаунта? ',
                    style: AppTypography.caption,
                    children: [
                      TextSpan(text: 'Регистрация', style: AppTypography.link),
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
