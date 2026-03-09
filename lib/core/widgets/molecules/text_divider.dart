import 'package:flutter/material.dart';

class TextDivider extends StatelessWidget {
  final Widget? text;
  const TextDivider({super.key, this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          const Expanded(
            child: Divider(
              color: Colors.grey,
              height: 1,
            ),
          ),
          const SizedBox(width: 8),
          if (text != null)
            text!
          else
            const Text(
              "OR",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          const SizedBox(width: 8),
          const Expanded(
            child: Divider(
              color: Colors.grey,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
