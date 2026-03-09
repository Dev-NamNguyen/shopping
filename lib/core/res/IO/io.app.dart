import 'dart:io';

import 'package:vnb_ban_hang/core/res/IO/io.base.dart';

class IOApp extends IOBase {
  @override
  bool get isAndroid => Platform.isAndroid;

  @override
  bool get isIOS => Platform.isIOS;
}
