import 'package:flutter/material.dart';

import '../../../core/Theme/app_colors.dart';

class AssetHeader extends StatelessWidget {
  const AssetHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      title: const Text("Assets"),
      centerTitle: true,
    );
  }
}