import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';

class AuthRegisterScreen extends StatelessWidget {
  const AuthRegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      title: 'Регистрация',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppTextField(label: 'Имя', hint: 'Павел'),
            const SizedBox(height: AppSpacing.lg),
            const AppTextField(
              label: 'Email',
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.lg),
            const AppTextField(
              label: 'Пароль',
              hint: 'Минимум 6 символов',
              obscureText: true,
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: 'Создать аккаунт',
              onPressed: () => context.go('/home'),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Center(
              child: GestureDetector(
                onTap: () => context.pushReplacement('/auth/login'),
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
