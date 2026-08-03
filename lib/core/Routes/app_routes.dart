import 'package:flutter/material.dart';

import '../../feature/Asset/asset_new_screen.dart';
import '../../feature/Asset/asset_scan_result_screen.dart';
import '../../feature/Asset/assets_handover.dart';
import '../../feature/Home/home_screen.dart';
import '../../feature/Login/login_screen.dart';
import '../../feature/Asset/asset_details_screen.dart';

class AppRoutes {
  static const login = "/";
  static const home = "/home";
  static const assetResult = "/asset-result";
  static const String assetDetails = '/asset-details';
  static const String assetHandover = '/asset-handover';
  static const String assetNew = '/asset-new';
  static const String assetScanResult = '/asset-scan-result';


  static Map<String, WidgetBuilder> routes = {
    login: (_) => const LoginScreen(),
    home: (_) => HomeScreen(),
    assetResult: (_) => const AssetDetailsScreen(),
    assetDetails: (_) => const AssetDetailsScreen(),
    assetHandover: (_) => const AssetsHandover(),
    assetScanResult: (_) => const AssetScanResultScreen(),
    assetNew: (_) => const AssetNewScreen(),
  };
}