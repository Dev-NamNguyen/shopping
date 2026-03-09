import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';

class ColorsApp extends ColorsBase {
  @override
  Color get primaryColor => Colors.blue;
  @override
  Color get itemColor => const Color(0xFF262626);
  @override
  Color get itemColor2 => const Color(0xFFBE2728);
  @override
  Color get themeColor => const Color(0xFFF36522);
  @override
  Color get secondThemeColor => const Color(0xFF0066CC);
  @override
  Color get backgroundColor => Colors.white;
  @override
  Color get textDarkColor => Colors.white;
  @override
  Color get notPriorityColor => Colors.grey[400]!;
  @override
  Color get productCardBackground => const Color(0xff6BD5E1);
  @override
  Color get delete => Colors.red;
  @override
  Color get formBackground => const Color(0xFFfcfeff);
}
