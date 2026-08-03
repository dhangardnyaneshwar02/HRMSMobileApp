import 'package:flutter/material.dart';

class AssetLoading extends StatelessWidget {
  const AssetLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}