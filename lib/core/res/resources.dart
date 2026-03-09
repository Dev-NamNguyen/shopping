import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.app.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';
import 'package:vnb_ban_hang/core/res/dimensions/dimensions.app.dart';
import 'package:vnb_ban_hang/core/res/dimensions/dimensions.base.dart';

class Resources {
  final BuildContext context;
  Resources(this.context);

  ColorsBase get colors => ColorsApp();
  DimensionsBase get dimensions => DimensionsApp();

  static Resources of(BuildContext context) {
    return Resources(context);
  }
}
