import 'package:material_ui/material_ui.dart';

/// Official Hopkid Brand Color System
class AppColors {
  AppColors._();

  static const Color brandPrimary = Color(0xFF3BA38B);
  static const Color brandSecondary = Color(0xFF057A70);
  static const Color brandAccent = Color(0xFFFABF14);
  static const Color brandBerry = Color(0xFFA7144C);

  static const Color backgroundPrimary = Color(0xFFF7F7F7);
  static const Color backgroundSecondary = Color(0xFFEBF7F4);
  static const Color surfacePrimary = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF8F8F8);

  static const Color mintPastel = Color(0xFFEBF7F4);
  static const Color peachPastel = Color(0xFFFFE4D4);
  static const Color lemonPastel = Color(0xFFF1F3CD);
  static const Color lavenderPastel = Color(0xFFCECAF5);

  static const Color primaryText = Color(0xFF242424);
  static const Color secondaryText = Color(0xFF545454);
  static const Color border = Color(0xFFEBEBEB);

  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFFABF14);
  static const Color error = Color(0xFFDB1215);
  static const Color info = Color(0xFF3BA38B);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [brandPrimary, brandSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
