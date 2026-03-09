import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class TrianglePainter extends CustomPainter {
  final Color color;

  TrianglePainter({this.color = Colors.orange});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, 0) // top center
      ..lineTo(0, size.height) // bottom left
      ..lineTo(size.width, size.height) // bottom right
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class TriangleContainer extends StatelessWidget {
  final Widget? child;
  final Color? color;
  final double width;
  final double height;
  const TriangleContainer({
    super.key,
    this.child,
    this.color,
    this.width = 200,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return Stack(
      alignment: Alignment.center,
      children: [
        CustomPaint(
          size: Size(width, height),
          painter: TrianglePainter(color: color ?? colors.themeColor),
        ),
        child != null
            ? Positioned.fill(
                child: Align(alignment: Alignment.center, child: child),
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}
