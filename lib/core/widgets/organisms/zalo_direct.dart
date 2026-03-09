import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/utils/zalo.dart';

class ZaloDirect extends StatefulWidget {
  const ZaloDirect({super.key});

  @override
  State<ZaloDirect> createState() => _ZaloDirectState();
}

class _ZaloDirectState extends State<ZaloDirect> {
  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Chat với chúng tôi qua Zalo',
      preferBelow: false,
      child: FloatingActionButton(
        heroTag:
            'zalo_direct' + DateTime.now().millisecondsSinceEpoch.toString(),
        onPressed: () => openZalo(context, mounted),
        backgroundColor: Colors.white, // Màu xanh đặc trưng của Zalo
        elevation: 6,
        child: Container(
          padding: EdgeInsets.all(8),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Logo Zalo
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  'https://iconlogovector.com/uploads/images/2024/11/sm-672c066b31fd3-Zalo.webp',
                  width: 32,
                  height: 32,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.chat_bubble,
                      color: Colors.white,
                      size: 28,
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    );
                  },
                ),
              ),
              // Online indicator
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.5),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        tooltip: 'Chat với chúng tôi qua Zalo',
      ),
    );
  }
}
