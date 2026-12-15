import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_scaffold.dart';

class AuthForgotPasswordScreen extends StatelessWidget {
  const AuthForgotPasswordScreen({super.key});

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
            const AppTextField(
              label: 'Email',
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: 'Восстановить пароль',
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
