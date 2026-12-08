import 'package:flutter/material.dart';

class CustomPopup extends StatelessWidget {
  final Widget child;
  final List<String> items;
  final Function(String) onSelected;

  const CustomPopup({
    super.key,
    required this.child,
    required this.items,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      offset: const Offset(0, 45),
      color: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) {
        return items.map((item) {
          return PopupMenuItem<String>(
            value: item,
            child: Text(
              item,
              style: const TextStyle(fontSize: 14, color: Color(0xFF222222)),
            ),
          );
        }).toList();
      },
      child: child,
    );
  }
}
