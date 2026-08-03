import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/Routes/app_routes.dart';
import '../../core/Theme/app_colors.dart';
import 'controller/asset_controller.dart';
import 'widgets/asset_status_chip.dart';

class AssetScanResultScreen extends StatelessWidget {
  const AssetScanResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan Result"),
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: Obx(() {
        final asset = controller.scannedAsset.value;
        if (asset == null) {
          return const Center(child: Text("No asset data available"));
        }

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(color: Color(0xFF34C759), shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                "Asset Scanned Successfully",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FB),
                  border: Border.all(color: const Color(0xFFE2E5EA)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E5EA),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.laptop_mac, size: 20, color: Colors.black54),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(asset.assetCode, style: const TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(asset.assetName, style: const TextStyle(fontSize: 12.5, color: Colors.black87)),
                              const SizedBox(height: 4),
                              AssetStatusChip(status: asset.assetStatus),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _row("Asset Category", asset.assetCategory),
                    _row("Owner", asset.owner),
                    _row("Location", asset.location),
                  ],
                ),
              ),

              const Spacer(),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.toNamed(AppRoutes.assetDetails),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("View Details"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.maybePop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("New Scan"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
          Text(value.isEmpty ? "-" : value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}