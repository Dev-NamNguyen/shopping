import 'package:flutter/material.dart';

class AddBar extends StatelessWidget {
  final int value;
  final Function()? addItem;
  final Function()? removeItem;
  const AddBar(
      {super.key,
      required this.value,
      required this.addItem,
      required this.removeItem});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      width: 100,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
              icon: Icon(
                Icons.remove,
                color: value <= 1 ? Colors.grey : Colors.black,
                size: 10,
              ),
              onPressed: value > 1 ? removeItem : null),
          Text(value.toString()),
          IconButton(
              visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
              icon: const Icon(
                Icons.add,
                size: 10,
                color: Colors.black,
              ),
              onPressed: addItem),
        ],
      ),
    );
  }
}
