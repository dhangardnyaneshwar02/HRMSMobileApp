import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/Theme/app_colors.dart';
import 'asset_screen.dart';
import 'controller/asset_controller.dart';

class AssetEditScreen extends StatelessWidget {
  const AssetEditScreen({super.key});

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

  String _fmtDate(DateTime? d) => d == null
      ? "Select date"
      : "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";

  Widget _datePickerField({
    required BuildContext context,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: _decoration(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_fmtDate(value)),
            const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.black45),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetController>();

    return Scaffold(
      backgroundColor: const Color(0xffF6F8FB),
      appBar: AppBar(
        title: const Text("Edit Asset"),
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
                TextField(controller: controller.editAssetNameCtrl, decoration: _decoration()),
                const SizedBox(height: 12),

                _label("Asset Status", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.editSelectedStatusId.value,
                  items: controller.statuses
                      .map((item) => DropdownMenuItem(value: item.id, child: Text(item.name)))
                      .toList(),
                  onChanged: (v) => controller.editSelectedStatusId.value = v,
                ),
                const SizedBox(height: 12),

                _label("Asset Category", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.editSelectedCategoryId.value,
                  items: controller.categories
                      .map((item) => DropdownMenuItem(value: item.id, child: Text(item.name)))
                      .toList(),
                  onChanged: (v) => controller.editSelectedCategoryId.value = v,
                ),
                const SizedBox(height: 12),

                _label("Asset Type", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.editSelectedTypeId.value,
                  items: controller.types
                      .map((item) => DropdownMenuItem(value: item.id, child: Text(item.name)))
                      .toList(),
                  onChanged: (v) => controller.editSelectedTypeId.value = v,
                ),
                const SizedBox(height: 12),

                _label("Branch", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.editSelectedBranchId.value,
                  items: controller.branches
                      .map((item) => DropdownMenuItem(value: item.id, child: Text(item.name)))
                      .toList(),
                  onChanged: (v) => controller.editSelectedBranchId.value = v,
                ),
                const SizedBox(height: 12),

                _label("Department", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.editSelectedDepartmentId.value,
                  items: controller.departments
                      .map((item) => DropdownMenuItem(value: item.id, child: Text(item.name)))
                      .toList(),
                  onChanged: (v) => controller.editSelectedDepartmentId.value = v,
                ),
                const SizedBox(height: 12),

                _label("Business Unit", required: true),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  decoration: _decoration(),
                  value: controller.editSelectedBusinessUnitId.value,
                  items: controller.businessUnits
                      .map((item) => DropdownMenuItem(value: item.id, child: Text(item.name)))
                      .toList(),
                  onChanged: (v) => controller.editSelectedBusinessUnitId.value = v,
                ),
                const SizedBox(height: 12),

                _label("Owner"),
                const SizedBox(height: 4),
                TextField(controller: controller.editOwnerCtrl, decoration: _decoration()),
                const SizedBox(height: 12),

                _label("Location"),
                const SizedBox(height: 4),
                TextField(controller: controller.editLocationCtrl, decoration: _decoration()),
                const SizedBox(height: 20),

                _sectionLabel("Device Details"),
                const SizedBox(height: 10),
                _label("Manufacturer"),
                const SizedBox(height: 4),
                TextField(controller: controller.editManufacturerCtrl, decoration: _decoration()),
                const SizedBox(height: 12),

                _label("Model"),
                const SizedBox(height: 4),
                TextField(controller: controller.editModelCtrl, decoration: _decoration()),
                const SizedBox(height: 12),

                _label("Serial Number"),
                const SizedBox(height: 4),
                TextField(controller: controller.editSerialNumberCtrl, decoration: _decoration()),
                const SizedBox(height: 12),

                _label("Production Year"),
                const SizedBox(height: 4),
                TextField(
                  controller: controller.editProductionYearCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _decoration(),
                ),
                const SizedBox(height: 20),

                _sectionLabel("Procurement"),
                const SizedBox(height: 10),
                _label("Purchase Date", required: true),
                const SizedBox(height: 4),
                _datePickerField(
                  context: context,
                  value: controller.editPurchaseDate.value,
                  onTap: () => controller.pickEditDate(context, field: 'purchase'),
                ),
                const SizedBox(height: 12),

                _label("Purchase Price", required: true),
                const SizedBox(height: 4),
                TextField(
                  controller: controller.editPriceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _decoration(),
                ),
                const SizedBox(height: 12),

                _label("Actual Value"),
                const SizedBox(height: 4),
                TextField(
                  controller: controller.editActualValueCtrl,
                  keyboardType: TextInputType.number,
                  decoration: _decoration(),
                ),
                const SizedBox(height: 12),

                _label("Warranty Expiry Date"),
                const SizedBox(height: 4),
                _datePickerField(
                  context: context,
                  value: controller.editWarrantyExpiryDate.value,
                  onTap: () => controller.pickEditDate(context, field: 'warranty'),
                ),
                const SizedBox(height: 12),

                _label("Maintenance Due Date"),
                const SizedBox(height: 4),
                _datePickerField(
                  context: context,
                  value: controller.editMaintenanceDueDate.value,
                  onTap: () => controller.pickEditDate(context, field: 'maintenance'),
                ),
                const SizedBox(height: 20),

                _sectionLabel("Description"),
                const SizedBox(height: 10),
                TextField(
                  controller: controller.editDescriptionCtrl,
                  maxLines: 3,
                  decoration: _decoration(),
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
                        onPressed: controller.updatingAsset.value
                            ? null
                            : () async {
                          final success = await controller.submitEdit();
                          if (success) {
                            // Same behavior as Add: land directly back on
                            // the list, not on the Details screen.
                            Get.offAll(() => const AssetScreen());
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: controller.updatingAsset.value
                            ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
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