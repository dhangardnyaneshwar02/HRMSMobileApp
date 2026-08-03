import 'package:flutter/material.dart';

class AssetEmpty extends StatelessWidget {
  const AssetEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 70,
            color: Colors.grey,
          ),
          SizedBox(height: 10),
          Text(
            "No Assets Found",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}