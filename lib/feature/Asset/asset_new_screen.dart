import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/Theme/app_colors.dart';
import 'controller/asset_controller.dart';
import 'asset_screen.dart';
import 'asset_add_success_screen.dart';

class AssetNewScreen extends StatelessWidget {
  const AssetNewScreen({super.key});

  InputDecoration _decoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E5EA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E5EA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 12, color: Colors.black54),
        children: [
          TextSpan(text: text),
          if (required) const TextSpan(text: " *", style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.primaryBlue,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetController>();

    return Scaffold(
      backgroundColor: const Color(0xffF6F8FB),
      appBar: AppBar(
        title: const Text("New Asset"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Obx(
                () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionLabel("General"),
                const SizedBox(height: 10),
                _label("Asset Name", required: true),
                const SizedBox(height: 4),
                TextField(controller: controller.newAssetNameCtrl, decoration: _decoration()),
                const SizedBox(height: 12),

                // Asset Status
                _label("Asset Status", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.selectedStatusId.value,
                  items: controller.statuses.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
                  onChanged: (v) => controller.selectedStatusId.value = v,
                ),
                const SizedBox(height: 12),

                // Category
                _label("Asset Category", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.selectedCategoryId.value,
                  items: controller.categories.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
                  onChanged: (v) => controller.selectedCategoryId.value = v,
                ),
                const SizedBox(height: 12),

                // Type
                _label("Asset Type", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.selectedTypeId.value,
                  items: controller.types.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
                  onChanged: (v) => controller.selectedTypeId.value = v,
                ),
                const SizedBox(height: 12),

                // Branch
                _label("Branch", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.selectedBranchId.value,
                  items: controller.branches.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
                  onChanged: (v) => controller.selectedBranchId.value = v,
                ),
                const SizedBox(height: 12),

                // Department
                _label("Department", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.selectedDepartmentId.value,
                  items: controller.departments.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
                  onChanged: (v) => controller.selectedDepartmentId.value = v,
                ),
                const SizedBox(height: 12),

                // Business Unit
                _label("Business Unit", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.selectedBusinessUnitId.value,
                  items: controller.businessUnits.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
                  onChanged: (v) => controller.selectedBusinessUnitId.value = v,
                ),
                const SizedBox(height: 12),

                _label("Owner"),
                const SizedBox(height: 4),
                TextField(controller: controller.newAssetOwnerCtrl, decoration: _decoration()),
                const SizedBox(height: 12),

                _label("Asset Tag Number", required: true),
                const SizedBox(height: 4),
                TextField(controller: controller.newAssetTagNumberCtrl, decoration: _decoration()),
                const SizedBox(height: 20),

                _sectionLabel("Procurement"),
                const SizedBox(height: 10),
                _label("Purchase Date", required: true),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () => controller.pickNewAssetPurchaseDate(context),
                  child: InputDecorator(
                    decoration: _decoration(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("${controller.newAssetPurchaseDate.value.day.toString().padLeft(2, '0')}/${controller.newAssetPurchaseDate.value.month.toString().padLeft(2, '0')}/${controller.newAssetPurchaseDate.value.year}"),
                        const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.black45),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                _label("Purchase Price", required: true),
                const SizedBox(height: 4),
                TextField(controller: controller.newAssetPriceCtrl, keyboardType: TextInputType.number, decoration: _decoration()),
                const SizedBox(height: 12),

                _label("Purchase Order Number", required: true),
                const SizedBox(height: 4),
                TextField(controller: controller.newAssetPurchaseOrderNumberCtrl, decoration: _decoration()),
                const SizedBox(height: 20),

                _sectionLabel("Invoice / Bill"),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: controller.extractingInvoice.value ? null : () => controller.pickInvoice(),
                  icon: controller.extractingInvoice.value
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.upload_file_outlined),
                  label: Text(
                    controller.extractingInvoice.value
                        ? "Reading invoice..."
                        : (controller.selectedInvoice.value != null
                        ? "Selected: ${controller.selectedInvoice.value!.name}"
                        : "Upload Invoice\nPDF, JPG (Max 5mb)"),
                    textAlign: TextAlign.left,
                  ),
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.maybePop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("Cancel"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: controller.creatingAsset.value ? null : () async {
                          final success = await controller.submit();
                          if (success) {
                            // it navigates to the list itself when done.
                            Get.off(() => const AssetAddSuccessScreen());
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: controller.creatingAsset.value
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text("Save"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}