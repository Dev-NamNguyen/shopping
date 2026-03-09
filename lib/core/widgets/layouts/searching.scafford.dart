import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/widgets/molecules/search_bar_action.dart';

class SearchingScafford extends StatelessWidget {
  const SearchingScafford({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Row(
          children: [
            IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back_ios),
            ),
            const SearchBarAction(),
          ],
        ),
      ),
    );
  }
}
