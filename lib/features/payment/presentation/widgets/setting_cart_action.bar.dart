import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/widgets/atoms/theme.button.dart';

class SettingsCartActionBar extends StatefulWidget {
  final Function(bool)? callbackChooseAll;
  final Function()? callbackDelete;
  final bool isChooseAll;
  const SettingsCartActionBar({
    super.key,
    this.callbackChooseAll,
    this.callbackDelete,
    this.isChooseAll = false,
  });

  @override
  State<SettingsCartActionBar> createState() => _SettingsCartActionBarState();
}

class _SettingsCartActionBarState extends State<SettingsCartActionBar> {
  // bool _isChooseAll = false;

  // @override
  // void initState() {
  //   super.initState();
  //   _isChooseAll = widget.isChooseAll;
  // }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 80),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          height: 60,
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(3, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 50,
                  alignment: Alignment.topRight,
                  child: ThemeButton(
                    title: "Xoá",
                    type: ThemeButtonType.large,
                    onPressed: widget.callbackDelete,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
