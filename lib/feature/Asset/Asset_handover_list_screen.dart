import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/Routes/app_routes.dart';
import '../../core/Theme/app_colors.dart';
import '../Reuse_Widgets/header_bg.dart';
import '../Reuse_Widgets/home_screen_constent.dart';
import 'controller/asset_controller.dart';
import 'model/Asset_handover_model.dart';

/// List of handover transactions — mirrors AssetScreen's layout (header,
class AssetHandoverListScreen extends StatefulWidget {
  const AssetHandoverListScreen({super.key});

  @override
  State<AssetHandoverListScreen> createState() => _AssetHandoverListScreenState();
}

class _HandoverTile extends StatelessWidget {
  final AssetHandoverModel handover;
  final double scale;
  final VoidCallback onTap;

  const _HandoverTile({
    required this.handover,
    required this.scale,
    required this.onTap,
  });

  String get _formattedDate {
    final date = handover.handOverDate;
    if (date == null) return '-';
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(12 * scale),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE2E5EA)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    handover.assetName.isEmpty ? handover.assetNumber : handover.assetName,
                    style: TextStyle(
                      fontSize: 14 * scale,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Text(
                  handover.number,
                  style: TextStyle(fontSize: 11 * scale, color: Colors.black45),
                ),
              ],
            ),
            SizedBox(height: 6 * scale),
            Row(
              children: [
                Icon(Icons.swap_horiz, size: 14 * scale, color: Colors.black45),
                SizedBox(width: 4 * scale),
                Expanded(
                  child: Text(
                    "${handover.handOverBy} → ${handover.handOverTo}",
                    style: TextStyle(fontSize: 12.5 * scale, color: Colors.black87),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4 * scale),
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 13 * scale, color: Colors.black38),
                SizedBox(width: 4 * scale),
                Text(_formattedDate, style: TextStyle(fontSize: 12 * scale, color: Colors.black54)),
                SizedBox(width: 12 * scale),
                if (handover.department.isNotEmpty) ...[
                  Icon(Icons.apartment_outlined, size: 13 * scale, color: Colors.black38),
                  SizedBox(width: 4 * scale),
                  Text(handover.department, style: TextStyle(fontSize: 12 * scale, color: Colors.black54)),
                ],
                if (handover.branch.isNotEmpty) ...[
                  SizedBox(width: 12 * scale),
                  Icon(Icons.place_outlined, size: 13 * scale, color: Colors.black38),
                  SizedBox(width: 4 * scale),
                  Text(handover.branch, style: TextStyle(fontSize: 12 * scale, color: Colors.black54)),
                ],
              ],
            ),
            if (handover.remarks.isNotEmpty) ...[
              SizedBox(height: 6 * scale),
              Text(
                handover.remarks,
                style: TextStyle(fontSize: 12 * scale, color: Colors.black45, fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AssetHandoverListScreenState extends State<AssetHandoverListScreen> {
  final AssetController controller = Get.find<AssetController>();

  @override
  void initState() {
    super.initState();
    controller.loadHandovers();
  }

  @override
  Widget build(BuildContext context) {
    final scale = (MediaQuery.of(context).size.width / 402).clamp(0.85, 1.1);

    return Scaffold(
      backgroundColor: const Color(0xffF6F8FB),
      body: HomeScreenConstent(
        body: Column(
          children: [
            HeaderBackground(
              scale: scale,
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.maybePop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.arrow_back_ios_new, color: AppColors.textDark),
                    ),
                  ),
                  SizedBox(width: 8 * scale),
                  Text(
                    "Asset Handover List",
                    style: TextStyle(
                      fontSize: 24 * scale,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            /// + New Handover — opens the create-handover form. Note this
            /// form expects controller.scannedAsset to already be set
            /// (normally done via the "Handover" button on Asset Details);
            /// opened from here without a pre-selected asset, its asset
            /// summary card will show placeholders until one is picked.
            Padding(
              padding: EdgeInsets.fromLTRB(16 * scale, 10 * scale, 16 * scale, 10 * scale),
              child: SizedBox(
                width: double.infinity,
                height: 48 * scale,
                child: ElevatedButton.icon(
                  onPressed: () {
                    controller.resetHandoverForm();
                    Get.toNamed(AppRoutes.assetHandover);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text("New Handover", style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ),

            /// Handover List — from GET $base/api/assethandover/list
            Expanded(
              child: Obx(() {
                if (controller.handoverLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.handovers.isEmpty) {
                  return const Center(
                    child: Text("No Handovers Found", style: TextStyle(fontSize: 16)),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.loadHandovers,
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16 * scale, vertical: 8 * scale),
                    itemCount: controller.handovers.length,
                    itemBuilder: (context, index) {
                      final handover = controller.handovers[index];
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12 * scale),
                        child: _HandoverTile(
                          handover: handover,
                          scale: scale,
                          onTap: () async {
                            final opened = await controller.openHandoverAsset(handover);
                            if (opened) {
                              Get.toNamed(AppRoutes.assetDetails);
                            }
                          },
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}