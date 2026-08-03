import 'package:altroz/feature/Asset/controller/asset_controller.dart';
import 'package:altroz/feature/Reuse_Widgets/header_bg.dart';
import 'package:altroz/feature/Reuse_Widgets/home_screen_constent.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

import '../../core/Theme/app_colors.dart';

class AssetsHandover extends StatelessWidget {
  const AssetsHandover({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AssetController());

    final scale =
    (MediaQuery.of(context).size.width / 402).clamp(0.85, 1.1);

    return Scaffold(
      backgroundColor: const Color(0xffF6F8F8),
      body: HomeScreenConstent(
        body: Column(
          children: [
            HeaderBackground(
              scale: scale,
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  SizedBox(width: 8 * scale),
                  Obx(
                        () => Text(
                      controller.isEditingHandover ? "Edit Handover" : "Asset Handover",
                      style: TextStyle(
                        fontSize: 24 * scale,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 16 * scale,
                  vertical: 10 * scale,
                ),
                child: Obx(
                      () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionLabel("Asset Details", scale),
                      SizedBox(height: 8 * scale),
                      _assetCard(controller, scale),
                      SizedBox(height: 20 * scale),

                      _sectionLabel("Handover To", scale),
                      SizedBox(height: 10 * scale),
                      _fieldLabel("Employee ID", scale, required: true),
                      SizedBox(height: 4 * scale),
                      TextField(
                        controller: controller.handoverToEmployeeIdCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          scale,
                          hint: "Enter the employee's id",
                        ),
                      ),
                      SizedBox(height: 12 * scale),
                      _fieldLabel("Handover Date", scale, required: true),
                      SizedBox(height: 4 * scale),
                      _dateField(
                        date: controller.handoverDate.value,
                        scale: scale,
                        onTap: () => controller.pickHandoverDate(context),
                      ),
                      SizedBox(height: 12 * scale),
                      _fieldLabel("Location", scale, required: true),
                      SizedBox(height: 4 * scale),
                      TextField(
                        controller: controller.locationCtrl,
                        decoration: _inputDecoration(
                          scale,
                          hint: "Enter location (e.g. Pune Office)",
                        ),
                      ),
                      SizedBox(height: 20 * scale),

                      _fieldLabel("Remarks", scale),
                      SizedBox(height: 4 * scale),
                      TextField(
                        controller: controller.remarksCtrl,
                        maxLines: 2,
                        decoration: _inputDecoration(
                          scale,
                          hint: "Enter remarks (optional)",
                        ),
                      ),
                      SizedBox(height: 24 * scale),

                      SizedBox(
                        width: double.infinity,
                        height: 48 * scale,
                        child: ElevatedButton(
                          onPressed: controller.submitting.value
                              ? null
                              : controller.submitHandover,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: controller.submitting.value
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : Text(
                            controller.isEditingHandover ? "Update Handover" : "Submit Handover",
                            style: TextStyle(
                              fontSize: 15 * scale,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 16 * scale),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, double scale) => Text(
    text,
    style: TextStyle(
      fontSize: 14 * scale,
      fontWeight: FontWeight.w600,
      color: AppColors.textDark,
    ),
  );

  Widget _fieldLabel(String text, double scale, {bool required = false}) {
    return RichText(
      text: TextSpan(
        style: TextStyle(fontSize: 12 * scale, color: Colors.black54),
        children: [
          TextSpan(text: text),
          if (required)
            const TextSpan(text: " *", style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _assetCard(AssetController controller, double scale) {
    return Container(
      padding: EdgeInsets.all(12 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        border: Border.all(color: const Color(0xFFE2E5EA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 40 * scale,
            height: 40 * scale,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E5EA),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.laptop_mac, size: 20 * scale, color: Colors.black54),
          ),
          SizedBox(width: 12 * scale),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.assetId,
                style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 2 * scale),
              Text(
                controller.assetName,
                style: TextStyle(fontSize: 12 * scale, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dateField({
    required DateTime date,
    required double scale,
    required VoidCallback onTap,
  }) {
    final formatted =
        "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: _inputDecoration(scale),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(formatted, style: TextStyle(fontSize: 14 * scale)),
            Icon(Icons.calendar_today_outlined, size: 16 * scale, color: Colors.black45),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(double scale, {String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13 * scale, color: Colors.black38),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 12 * scale,
        vertical: 12 * scale,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      filled: true,
      fillColor: Colors.white,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}