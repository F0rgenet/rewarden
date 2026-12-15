import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFF121116);
  static const surface = Color(0xFF211F29);
  static const surfaceHigh = Color(0xFF2B2835);

  static const textPrimary = Color(0xFFF4F3F8);
  static const textSecondary = Color(0xFF8B8798);
  static const onPrimary = Color(0xFFFFFFFF);

  static const border = Color(0xFF454150);
  static const hairline = Color(0x14FFFFFF);

  static const primary = Color(0xFFFF884B);
  static const secondary = Color(0xFF9563D9);
  static const success = Color(0xFF42C987);
  static const successDeep = Color(0xFF2E9E6C);
  static const error = Color(0xFFF05D66);

  static const gold = Color(0xFFFFC24B);
  static const goldLight = Color(0xFFFFDE85);
  static const goldDeep = Color(0xFFEF9E2B);
  static const goldRim = Color(0xFFD8891F);
  static const flame = Color(0xFFFFDFC0);

  static const primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFF9A4E), Color(0xFFFF7E3B)],
  );

  static const purpleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFA96BF0), Color(0xFF8B4FD9)],
  );

  static const bannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3FD0), Color(0xFF9563D9), Color(0xFF6D34B8)],
  );

  static const fireGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFA43D), Color(0xFFF2703A)],
  );

  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold],
  );
}
