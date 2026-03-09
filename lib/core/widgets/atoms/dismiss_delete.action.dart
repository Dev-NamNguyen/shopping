import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/utils/show_dialog.utils.dart';

class DismissDeleteAction extends StatelessWidget {
  final Widget child;
  final Function() dismissCallback;
  final SlidableController? slidableController;
  const DismissDeleteAction({
    super.key,
    this.slidableController,
    required this.child,
    required this.dismissCallback,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(key),
      controller: slidableController,
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            borderRadius: BorderRadius.circular(8),
            padding: const EdgeInsets.only(right: 8),
            onPressed: (context) {
              showAlertDialog(
                context: context,
                title: "Xoá sản phẩm",
                content: "Bạn có chắc muốn xoá sản phẩm này khỏi giỏ hàng?",
                onActionPressed: () {
                  dismissCallback();
                },
                onCancelPressed: () {},
              );
            },
            backgroundColor: context.resources.colors.backgroundColor,
            foregroundColor: context.resources.colors.delete,
            icon: Icons.delete,
            label: "Xoá",
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [child],
      ),
    );
  }
}
