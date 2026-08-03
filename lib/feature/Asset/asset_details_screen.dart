import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/Routes/app_routes.dart';
import '../../core/Theme/app_colors.dart';
import 'controller/asset_controller.dart';
import 'asset_edit_screen.dart';
import 'model/asset_model.dart';
import 'widgets/asset_status_chip.dart';
import 'widgets/asset_info_tile.dart';
import 'widgets/asset_loading.dart';

class AssetDetailsScreen extends StatelessWidget {
  const AssetDetailsScreen({super.key});

  String _fmt(DateTime? d) => d == null ? "-" : "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";

  String _price(num v) => v == 0 ? "-" : "₹${v.toStringAsFixed(2)}";

  @override
  Widget build(BuildContext context) {
    final AssetController controller = Get.find<AssetController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Asset Details"),
        backgroundColor: AppColors.primary,
        actions: [
          TextButton(
            onPressed: () {
              final asset = controller.scannedAsset.value;
              if (asset == null) return;
              controller.populateEditForm(asset);
              Get.to(() => const AssetEditScreen());
            },
            child: const Text("Edit", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.scanLoading.value) {
          return const AssetLoading();
        }

        final AssetModel? asset = controller.scannedAsset.value;

        if (asset == null) {
          return Center(
            child: Text(
              controller.errorMessage.value.isNotEmpty
                  ? controller.errorMessage.value
                  : "No asset data available",
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header card
                    Card(
                      elevation: 0,
                      color: const Color(0xFFF8F9FB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFFE9EBF0)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDEFF3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.laptop_mac, color: Colors.black54),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    asset.assetName,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  AssetStatusChip(status: asset.assetStatus),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Flat info list, matching the Figma "Asset Details" screen
                    AssetInfoTile(label: "Asset Category", value: asset.assetCategory),
                    AssetInfoTile(label: "Asset Type", value: asset.assetType),
                    AssetInfoTile(label: "Department", value: asset.department),
                    AssetInfoTile(label: "Business Unit", value: asset.businessUnit),
                    AssetInfoTile(label: "Owner", value: asset.owner),
                    AssetInfoTile(label: "Purchase Date", value: _fmt(asset.purchaseDate)),
                    AssetInfoTile(label: "Purchase Price", value: _price(asset.purchasePrice)),
                    AssetInfoTile(label: "Location", value: asset.location),
                    AssetInfoTile(label: "Model", value: asset.model),
                    AssetInfoTile(label: "Serial Number", value: asset.serialNumber),
                    AssetInfoTile(label: "Warranty Expiry Date", value: _fmt(asset.warrantyExpiryDate)),

                    if (asset.description.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text("Description", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(asset.description),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom action buttons, matching Figma
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.toNamed(AppRoutes.assetHandover),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("Handover"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // TODO: wire an update-status action/endpoint.
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("Update Status"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}