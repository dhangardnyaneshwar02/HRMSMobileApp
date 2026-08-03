import 'package:flutter/material.dart';

class AssetStatusChip extends StatelessWidget {
  final String status;

  const AssetStatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.green.shade100;
    Color text = Colors.green.shade800;

    switch (status.toLowerCase()) {
      case "maintenance":
        bg = Colors.orange.shade100;
        text = Colors.orange.shade800;
        break;

      case "inactive":
        bg = Colors.red.shade100;
        text = Colors.red.shade800;
        break;

      case "asset assign":
      case "active":
        bg = Colors.green.shade100;
        text = Colors.green.shade800;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: text,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}