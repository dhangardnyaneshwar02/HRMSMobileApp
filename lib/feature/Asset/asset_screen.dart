import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/Routes/app_routes.dart';
import '../../core/Theme/app_colors.dart';
import '../Reuse_Widgets/header_bg.dart';
import '../Reuse_Widgets/home_screen_constent.dart';
import 'Asset_handover_list_screen.dart';
import 'controller/asset_controller.dart';
import 'widgets/asset_card.dart';
import 'asset_scan_screen.dart';

class AssetScreen extends StatelessWidget {
  const AssetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AssetController());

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
                  // Figma shows a hamburger/drawer icon here, not a back arrow,
                  // since Assets is a top-level tab.
                  InkWell(
                    // TODO: wire to your drawer/menu once available. For now
                    // this mirrors the Figma icon but pops back like before.
                    onTap: () => Navigator.maybePop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.menu, color: AppColors.textDark),
                    ),
                  ),
                  SizedBox(width: 8 * scale),
                  Text(
                    "Assets",
                    style: TextStyle(
                      fontSize: 24 * scale,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// Search
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16 * scale,
                vertical: 10 * scale,
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search Assets",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            /// + New Asset button — now wired to the New Asset form screen
            Padding(
              padding: EdgeInsets.fromLTRB(16 * scale, 0, 16 * scale, 10 * scale),
              child: SizedBox(
                width: double.infinity,
                height: 48 * scale,
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.assetNew),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    "New Asset",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),

            /// Asset List — from GET $base/api/asset/list via AssetController.loadAssets()
            Expanded(
              child: Obx(() {
                if (controller.loading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.assets.isEmpty) {
                  return const Center(
                    child: Text("No Assets Found", style: TextStyle(fontSize: 16)),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.loadAssets,
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16 * scale,
                      vertical: 8 * scale,
                    ),
                    itemCount: controller.assets.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12 * scale),
                        child: AssetCard(
                          asset: controller.assets[index],
                          onTap: () {
                            controller.scannedAsset.value = controller.assets[index];
                            Get.toNamed(AppRoutes.assetDetails);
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

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          switch (index) {
            case 0:
              break;
            case 1:
              Get.to(() => const AssetScanScreen());
              break;
            case 2:
              Get.to(() => const AssetHandoverListScreen());
              break;
            case 3:
            // TODO: wire More screen once it exists.
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), label: 'Assets'),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Handover'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}