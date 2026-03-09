import 'package:flutter/material.dart';

class SearchBarAction extends StatelessWidget {
  const SearchBarAction({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        color: Colors.grey[200],
        child: const Row(
          children: [
            Icon(Icons.search, color: Colors.black),
            SizedBox(width: 8),
            Text("Giay Yonex")
          ],
        ),
      ),
    );
  }
}
