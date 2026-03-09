import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/resources.dart';

extension AppContextExtension on BuildContext {
  Resources get resources => Resources.of(this);
}
