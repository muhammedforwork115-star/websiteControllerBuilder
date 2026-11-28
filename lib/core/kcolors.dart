import 'package:material_ui/material_ui.dart';

abstract final class KColors {
  static const int secondary = 0xFF4B4CED;

  static const int white = 0xFFFFFFFF;
  static const int transparent = 0x00000000;
  static const int white70 = 0xB3FFFFFF;

  static const int dashboardSurfaceSec = 0xFF2A2A2A;
  static const int dashboardCardBackground = 0xFF172033;
  static const int subtleMuted = 0xFF9CAFCB;
  static const int statusBackground = 0xFF254A3E;
  static const int statusForeground = 0xFF82E1B2;
  static const int success = 0xFF69D4AA;
  static const int mainBackground = 0xFF171616;
  static const int secondBackground = 0xFF1E1E1E;
  static const int activeItemBackground = 0xFF9D2062;
}

extension AppColorConversion on int {
  Color toColor() => Color(this);
}
