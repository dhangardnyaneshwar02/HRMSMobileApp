import 'dart:io';
import 'package:collection/collection.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../../core/Utils/services/Assets_service/assets_service.dart';
import '../model/Asset_handover_model.dart';
import '../model/asset_lookup_model.dart';
import '../model/asset_model.dart';
// ^ adjust this import path to wherever AssetsService actually lives in your project

class AssetController extends GetxController {
  /// Compact, short-lived toast — replaces the default full-width
  /// Get.snackbar banner with a small rounded popup near the bottom.
  void _toast(String message, {bool isError = false}) {
    Get.snackbar(
      '',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
      colorText: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 10,
      maxWidth: 320,
      titleText: const SizedBox.shrink(),
      messageText: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
      ),
      isDismissible: true,
    );
  }

// Existing lists
  final RxList<AssetModel> assets = <AssetModel>[].obs;
  final RxBool loading = false.obs;

  // Single declaration for creatingAsset
  final RxBool creatingAsset = false.obs;

  // New Dynamic Lookups
  final RxList<AssetLookupItem> statuses = <AssetLookupItem>[].obs;
  final RxList<AssetLookupItem> categories = <AssetLookupItem>[].obs;
  final RxList<AssetLookupItem> departments = <AssetLookupItem>[].obs;
  final RxList<AssetLookupItem> branches = <AssetLookupItem>[].obs;
  final RxList<AssetLookupItem> businessUnits = <AssetLookupItem>[].obs;
  final RxList<AssetLookupItem> types = <AssetLookupItem>[].obs;

  // New Selected IDs
  final RxnInt selectedStatusId = RxnInt();
  final RxnInt selectedCategoryId = RxnInt();
  final RxnInt selectedDepartmentId = RxnInt();
  final RxnInt selectedBranchId = RxnInt();
  final RxnInt selectedBusinessUnitId = RxnInt();
  final RxnInt selectedTypeId = RxnInt();

  // ---------- Scan / details ----------
  final Rx<AssetModel?> scannedAsset = Rx<AssetModel?>(null);
  final RxBool scanLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // ---------- Handover list ----------
  final RxList<AssetHandoverModel> handovers = <AssetHandoverModel>[].obs;
  final RxBool handoverLoading = false.obs;

  // ---------- Handover form ----------
  // Matches the real POST/PUT /api/assethandover contract:
  // { assetId, handoverDate, handoverToEmployeeId, location, remarks }
  // There's no "from employee"/"from date" on the wire — the API only
  // records who it's going TO and when, so those fields were dropped.
  //
  // NOTE: handoverToEmployeeId must be a numeric employee id. There's no
  // employee-lookup endpoint wired up yet, so this is a plain numeric text
  // field for now — swap for a proper employee picker once that lookup
  // exists.
  final handoverToEmployeeIdCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final remarksCtrl = TextEditingController();
  final Rx<DateTime> handoverDate = DateTime.now().obs;
  final RxBool submitting = false.obs;

  /// Set when editing an existing handover (PUT), null when creating a new
  /// one (POST). See [populateHandoverEditForm] / [resetHandoverForm].
  int? _editingHandoverId;
  bool get isEditingHandover => _editingHandoverId != null;

  // ---------- New Asset form (Consolidated) ----------
  final newAssetNameCtrl = TextEditingController();
  final newAssetOwnerCtrl = TextEditingController();
  final newAssetPriceCtrl = TextEditingController();
  final newAssetTagNumberCtrl = TextEditingController();
  final newAssetPurchaseOrderNumberCtrl = TextEditingController();
  final Rx<DateTime> newAssetPurchaseDate = DateTime.now().obs;
  final Rxn<PlatformFile> selectedInvoice = Rxn<PlatformFile>();
  final RxBool extractingInvoice = false.obs;

  /// Snapshot of the asset just created, for the success screen to show.
  /// Captured right before the form is cleared.
  Map<String, String>? lastAddedAssetSummary;

  // TODO: these dropdowns currently show display names only. Replace with
  // real IDs from your category/type lookup API once one exists — these
  // are placeholders so Add-Asset has *something* valid to submit.
  static const Map<String, int> _categoryIds = {
    "IT Equipment": 1,
    "Office Equipment": 2,
    "Furniture": 3,
    "AV Equipment": 4,
  };
  static const Map<String, int> _typeIds = {
    "Laptop": 1,
    "Printer": 2,
    "Projector": 3,
    "Chair": 4,
  };

  // ---------- Edit Asset form ----------
  final RxBool updatingAsset = false.obs;
  int? _editingAssetId;

  final editAssetNameCtrl = TextEditingController();
  final editOwnerCtrl = TextEditingController();
  final editManufacturerCtrl = TextEditingController();
  final editModelCtrl = TextEditingController();
  final editSerialNumberCtrl = TextEditingController();
  final editLocationCtrl = TextEditingController();
  final editDescriptionCtrl = TextEditingController();
  final editPriceCtrl = TextEditingController();
  final editActualValueCtrl = TextEditingController();
  final editProductionYearCtrl = TextEditingController();

  final Rx<DateTime> editPurchaseDate = DateTime.now().obs;
  final Rx<DateTime?> editWarrantyExpiryDate = Rx<DateTime?>(null);
  final Rx<DateTime?> editMaintenanceDueDate = Rx<DateTime?>(null);

  final RxnInt editSelectedStatusId = RxnInt();
  final RxnInt editSelectedCategoryId = RxnInt();
  final RxnInt editSelectedTypeId = RxnInt();
  final RxnInt editSelectedDepartmentId = RxnInt();
  final RxnInt editSelectedBranchId = RxnInt();
  final RxnInt editSelectedBusinessUnitId = RxnInt();

  String get assetId => scannedAsset.value?.assetCode ?? '-';
  String get assetName => scannedAsset.value?.assetName ?? '-';

  @override
  void onInit() {
    super.onInit();
    loadAssets();
    fetchLookups();
  }

  /// GET $base/api/asset/list
  Future<void> loadAssets() async {
    try {
      loading.value = true;
      assets.value = await AssetsService.getAssets();
    } catch (e) {
      _toast('Failed to load assets: $e', isError: true);
    } finally {
      loading.value = false;
    }
  }

  /// GET $base/api/scanner/asset/{code}
  Future<void> fetchAssetByCode(String code) async {
    try {
      scanLoading.value = true;
      errorMessage.value = '';
      final asset = await AssetsService.getAssetByCode(code);
      scannedAsset.value = asset;
      if (asset == null) {
        errorMessage.value = 'Asset not found for code: $code';
      }
    } catch (e) {
      errorMessage.value = 'Failed to fetch asset: $e';
      scannedAsset.value = null;
    } finally {
      scanLoading.value = false;
    }
  }

  /// GET $base/api/assethandover/list
  Future<void> loadHandovers() async {
    try {
      handoverLoading.value = true;
      handovers.value = await AssetsService.assethandover();
    } catch (e) {
      _toast('Failed to load handovers: $e', isError: true);
    } finally {
      handoverLoading.value = false;
    }
  }

  /// Loads the real asset behind a handover row (via its assetId), stores
  /// it in [scannedAsset] so the form's asset card shows real data, and
  /// pre-fills the handover form fields for editing (PUT) that row.
  /// Returns true on success.
  ///
  /// AssetsService.getAssetByCode already accepts a bare numeric id
  /// (see _extractAssetId), so no separate "get by id" endpoint is needed.
  Future<bool> openHandoverAsset(AssetHandoverModel handover) async {
    await fetchAssetByCode(handover.assetId.toString());
    if (scannedAsset.value == null) return false;
    populateHandoverEditForm(handover);
    return true;
  }

  /// Fills the handover form from an existing handover record and switches
  /// [submitHandover] into edit (PUT) mode.
  ///
  /// Note: the list endpoint (GET /api/assethandover/list) doesn't return a
  /// "location" field, only department/branch — so location is left blank
  /// here for the user to re-enter/confirm rather than guessing.
  void populateHandoverEditForm(AssetHandoverModel handover) {
    _editingHandoverId = handover.id;
    handoverToEmployeeIdCtrl.text = handover.handOverToId == 0 ? '' : handover.handOverToId.toString();
    remarksCtrl.text = handover.remarks;
    handoverDate.value = handover.handOverDate ?? DateTime.now();
    locationCtrl.clear();
  }

  /// Clears the handover form back to create (POST) mode. Call this when
  /// opening the "New Handover" flow fresh, so stale edit state from a
  /// previous row doesn't leak in.
  void resetHandoverForm() {
    _editingHandoverId = null;
    handoverToEmployeeIdCtrl.clear();
    locationCtrl.clear();
    remarksCtrl.clear();
    handoverDate.value = DateTime.now();
  }

  Future<void> pickHandoverDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: handoverDate.value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) handoverDate.value = picked;
  }

  Future<void> pickNewAssetPurchaseDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: newAssetPurchaseDate.value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) newAssetPurchaseDate.value = picked;
  }

  Future<void> submitHandover() async {
    final employeeId = int.tryParse(handoverToEmployeeIdCtrl.text.trim());
    if (employeeId == null) {
      _toast('Please enter a valid employee id to hand over to', isError: true);
      return;
    }
    if (locationCtrl.text.trim().isEmpty) {
      _toast('Please enter a location', isError: true);
      return;
    }

    try {
      submitting.value = true;

      if (isEditingHandover) {
        // PUT $base/api/assethandover/{id} — no assetId in the body, the
        // record is identified by the path id.
        await AssetsService.updateAssetHandover(_editingHandoverId!, {
          'handoverDate': handoverDate.value.toIso8601String(),
          'handoverToEmployeeId': employeeId,
          'location': locationCtrl.text.trim(),
          'remarks': remarksCtrl.text.trim(),
        });
        _toast('Handover updated');
      } else {
        if (scannedAsset.value == null) {
          _toast('No asset selected for handover', isError: true);
          return;
        }
        // POST $base/api/assethandover
        await AssetsService.submitAssetHandover({
          'assetId': scannedAsset.value!.id,
          'handoverDate': handoverDate.value.toIso8601String(),
          'handoverToEmployeeId': employeeId,
          'location': locationCtrl.text.trim(),
          'remarks': remarksCtrl.text.trim(),
        });
        _toast('Handover submitted');
      }

      resetHandoverForm();
      Get.back();
      loadHandovers();
    } catch (e) {
      _toast('Failed to submit handover: $e', isError: true);
    } finally {
      submitting.value = false;
    }
  }

  Future<void> fetchLookups() async {
    try {
      final data = await AssetsService.getAssetLookups();
      // Keys must match what AssetsService.getAssetLookups() returns:
      // 'statuses', 'categories', 'departments', 'branches', 'businessUnits', 'types'
      statuses.assignAll(data['statuses'] ?? []);
      categories.assignAll(data['categories'] ?? []);
      departments.assignAll(data['departments'] ?? []);
      branches.assignAll(data['branches'] ?? []);
      businessUnits.assignAll(data['businessUnits'] ?? []);
      types.assignAll(data['types'] ?? []);
    } catch (e) {
      _toast('Failed to load dropdowns: $e', isError: true);
    }
  }
  Future<void> pickInvoice() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result == null) return; // user canceled

    final file = result.files.first;
    selectedInvoice.value = file;
    _toast('File selected: ${file.name}');

    final ext = (file.extension ?? '').toLowerCase();
    if (ext == 'pdf') {
      await _autoFillFromInvoicePdf(file);
    } else {
      // Images aren't handled yet — that needs OCR, which isn't wired up.
      _toast(
        'Auto-fill currently only reads text from PDF invoices. '
            'Please fill the form manually for image uploads.',
        isError: true,
      );
    }
  }

  /// Reads a text-based PDF invoice and fills the New Asset form fields
  /// it can confidently find. Any field it can't find/match is left as-is
  /// so the user can fill it manually.
  Future<void> _autoFillFromInvoicePdf(PlatformFile file) async {
    if (file.path == null) {
      _toast('Could not read the selected file', isError: true);
      return;
    }

    try {
      extractingInvoice.value = true;

      final bytes = await File(file.path!).readAsBytes();
      final document = PdfDocument(inputBytes: bytes);
      final text = PdfTextExtractor(document).extractText();
      document.dispose();

      int filledCount = 0;

      String? _find(RegExp pattern) {
        final match = pattern.firstMatch(text);
        return match != null ? match.group(1)?.trim() : null;
      }

      // Asset Name
      final assetName = _find(RegExp(r'Asset Name\s*:\s*(.+)'));
      if (assetName != null && assetName.isNotEmpty) {
        newAssetNameCtrl.text = assetName;
        filledCount++;
      }

      // Owner
      final owner = _find(RegExp(r'Owner\s*:\s*(.+)'));
      if (owner != null && owner.isNotEmpty) {
        newAssetOwnerCtrl.text = owner;
        filledCount++;
      }

      // Purchase Order No
      final poNumber = _find(RegExp(r'Purchase Order No\s*:\s*(.+)'));
      if (poNumber != null && poNumber.isNotEmpty) {
        newAssetPurchaseOrderNumberCtrl.text = poNumber;
        filledCount++;
      }

      // Asset Tag No
      final tagNumber = _find(RegExp(r'Asset Tag No\s*:\s*(.+)'));
      if (tagNumber != null && tagNumber.isNotEmpty) {
        newAssetTagNumberCtrl.text = tagNumber;
        filledCount++;
      }

      // Grand Total -> Purchase Price (strip currency symbols/commas)
      final totalRaw = _find(RegExp(r'Grand Total[^\d]*([\d,]+\.?\d*)'));
      if (totalRaw != null) {
        final cleaned = totalRaw.replaceAll(',', '');
        final parsed = num.tryParse(cleaned);
        if (parsed != null) {
          newAssetPriceCtrl.text = parsed.toString();
          filledCount++;
        }
      }

      // Invoice Date -> Purchase Date (format: "14-Jul-2026")
      final dateRaw = _find(RegExp(r'Invoice Date\s*:\s*(.+)'));
      if (dateRaw != null) {
        final parsedDate = _parseInvoiceDate(dateRaw);
        if (parsedDate != null) {
          newAssetPurchaseDate.value = parsedDate;
          filledCount++;
        }
      }

      // Status / Department / Branch / Business Unit / Asset Type ->
      // matched against already-loaded lookup lists by name.
      final statusName = _find(RegExp(r'Status\s*:\s*(.+)'));
      final statusId = statusName == null ? null : _matchLookupId(statuses, statusName);
      if (statusId != null) {
        selectedStatusId.value = statusId;
        filledCount++;
      }

      final deptName = _find(RegExp(r'Department\s*:\s*(.+)'));
      final deptId = deptName == null ? null : _matchLookupId(departments, deptName);
      if (deptId != null) {
        selectedDepartmentId.value = deptId;
        filledCount++;
      }

      final branchName = _find(RegExp(r'Branch\s*:\s*(.+)'));
      final branchId = branchName == null ? null : _matchLookupId(branches, branchName);
      if (branchId != null) {
        selectedBranchId.value = branchId;
        filledCount++;
      }

      final buName = _find(RegExp(r'Business Unit\s*:\s*(.+)'));
      final buId = buName == null ? null : _matchLookupId(businessUnits, buName);
      if (buId != null) {
        selectedBusinessUnitId.value = buId;
        filledCount++;
      }

      final typeName = _find(RegExp(r'Asset Type\s*:\s*(.+)'));
      final typeId = typeName == null ? null : _matchLookupId(types, typeName);
      if (typeId != null) {
        selectedTypeId.value = typeId;
        filledCount++;
      }

      // Category has no direct label in the sample invoice format, so it
      // isn't auto-filled — left for the user to pick.

      if (filledCount > 0) {
        _toast('Auto-filled $filledCount field(s) from invoice');
      } else {
        _toast(
          'Could not recognize any fields in this PDF. Please fill manually.',
          isError: true,
        );
      }
    } catch (e) {
      _toast('Failed to read invoice PDF: $e', isError: true);
    } finally {
      extractingInvoice.value = false;
    }
  }

  /// Parses dates like "14-Jul-2026" from the invoice text.
  DateTime? _parseInvoiceDate(String raw) {
    final parts = raw.trim().split('-');
    if (parts.length != 3) return null;
    const months = {
      'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
      'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
    };
    final day = int.tryParse(parts[0]);
    final month = months[parts[1].toLowerCase()];
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  /// POST $base/api/asset/Add-Asset
  /// Returns true on success so the screen knows whether to pop.
  Future<bool> submit() async {
    // Validation: Ensure IDs are selected
    if (newAssetNameCtrl.text.trim().isEmpty || selectedCategoryId.value == null) {
      _toast('Please fill in required fields', isError: true);
      return false;
    }

    try {
      creatingAsset.value = true;
      final payload = {
        "assetName": newAssetNameCtrl.text.trim(),
        "assetStatusId": selectedStatusId.value,
        "assetCategoryId": selectedCategoryId.value,
        "departmentId": selectedDepartmentId.value,
        "branchId": selectedBranchId.value,
        "businessUnitId": selectedBusinessUnitId.value,
        "assetTypeId": selectedTypeId.value,
        "owner": newAssetOwnerCtrl.text.trim(),
        "purchaseDate": newAssetPurchaseDate.value.toIso8601String(),
        "purchasePrice": num.tryParse(newAssetPriceCtrl.text.trim()) ?? 0,
        "assetTagNumber": newAssetTagNumberCtrl.text.trim(),
        "purchaseOrderNumber": newAssetPurchaseOrderNumberCtrl.text.trim(),
      };

      await AssetsService.createAsset(payload);

      // Snapshot for the success screen, captured before the form clears.
      final categoryName = categories
          .firstWhereOrNull((c) => c.id == selectedCategoryId.value)
          ?.name ?? '-';
      lastAddedAssetSummary = {
        'assetName': newAssetNameCtrl.text.trim(),
        'assetCategory': categoryName,
        'owner': newAssetOwnerCtrl.text.trim().isEmpty ? '-' : newAssetOwnerCtrl.text.trim(),
        'assetTagNumber': newAssetTagNumberCtrl.text.trim(),
      };

      _resetNewAssetForm();
      return true;
    } catch (e) {
      _toast('Failed to create: $e', isError: true);
      return false;
    } finally {
      creatingAsset.value = false;
    }
  }

  /// Call this right before navigating to the edit screen, so the
  /// form starts with the currently scanned/viewed asset's values.
  void populateEditForm(AssetModel asset) {
    _editingAssetId = asset.id;
    editAssetNameCtrl.text = asset.assetName;
    editOwnerCtrl.text = asset.owner;
    editManufacturerCtrl.text = asset.manufacturer;
    editModelCtrl.text = asset.model;
    editSerialNumberCtrl.text = asset.serialNumber;
    editLocationCtrl.text = asset.location;
    editDescriptionCtrl.text = asset.description;
    editPriceCtrl.text = asset.purchasePrice == 0 ? '' : asset.purchasePrice.toString();
    editActualValueCtrl.text = asset.actualValue == 0 ? '' : asset.actualValue.toString();
    editProductionYearCtrl.text = asset.productionYear?.toString() ?? '';

    editPurchaseDate.value = asset.purchaseDate ?? DateTime.now();
    editWarrantyExpiryDate.value = asset.warrantyExpiryDate;
    editMaintenanceDueDate.value = asset.maintenanceDueDate;

    editSelectedStatusId.value = asset.assetStatusId == 0 ? null : asset.assetStatusId;
    editSelectedCategoryId.value = asset.assetCategoryId == 0 ? null : asset.assetCategoryId;
    editSelectedTypeId.value = asset.assetTypeId;
    // Department/branch/businessUnit come through as display names on
    // AssetModel, not ids, so try to resolve them against the loaded
    // lookup lists by matching name. Falls back to null (unselected)
    // if no match is found, which is safe — user can just reselect.
    editSelectedDepartmentId.value = _matchLookupId(departments, asset.department);
    editSelectedBranchId.value = _matchLookupId(branches, asset.branch);
    editSelectedBusinessUnitId.value = _matchLookupId(businessUnits, asset.businessUnit);
  }

  int? _matchLookupId(List<AssetLookupItem> list, String name) {
    if (name.isEmpty) return null;
    for (final item in list) {
      if (item.name.toLowerCase() == name.toLowerCase()) return item.id;
    }
    return null;
  }

  Future<void> pickEditDate(
      BuildContext context, {
        required String field, // 'purchase', 'warranty', or 'maintenance'
      }) async {
    final initial = switch (field) {
      'warranty' => editWarrantyExpiryDate.value ?? DateTime.now(),
      'maintenance' => editMaintenanceDueDate.value ?? DateTime.now(),
      _ => editPurchaseDate.value,
    };
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    switch (field) {
      case 'warranty':
        editWarrantyExpiryDate.value = picked;
        break;
      case 'maintenance':
        editMaintenanceDueDate.value = picked;
        break;
      default:
        editPurchaseDate.value = picked;
    }
  }

  /// PUT $base/api/asset/{id}
  /// Returns true on success so the screen knows whether to pop.
  Future<bool> submitEdit() async {
    if (_editingAssetId == null) {
      _toast('No asset selected to edit', isError: true);
      return false;
    }
    if (editAssetNameCtrl.text.trim().isEmpty) {
      _toast('Please fill in required fields', isError: true);
      return false;
    }

    try {
      updatingAsset.value = true;
      final payload = {
        "assetName": editAssetNameCtrl.text.trim(),
        "assetCategoryId": editSelectedCategoryId.value,
        "assetTypeId": editSelectedTypeId.value,
        "assetStatusId": editSelectedStatusId.value,
        "departmentId": editSelectedDepartmentId.value,
        "branchId": editSelectedBranchId.value,
        "businessUnitId": editSelectedBusinessUnitId.value,
        "location": editLocationCtrl.text.trim(),
        "owner": editOwnerCtrl.text.trim(),
        "manufacturer": editManufacturerCtrl.text.trim(),
        "model": editModelCtrl.text.trim(),
        "serialNumber": editSerialNumberCtrl.text.trim(),
        "productionYear": int.tryParse(editProductionYearCtrl.text.trim()),
        "purchaseDate": editPurchaseDate.value.toIso8601String(),
        "purchasePrice": num.tryParse(editPriceCtrl.text.trim()) ?? 0,
        "actualValue": num.tryParse(editActualValueCtrl.text.trim()) ?? 0,
        "warrantyExpiryDate": editWarrantyExpiryDate.value?.toIso8601String(),
        "maintenanceDueDate": editMaintenanceDueDate.value?.toIso8601String(),
        "description": editDescriptionCtrl.text.trim(),
        "images": "",
      };

      final ok = await AssetsService.updateAsset(_editingAssetId!, payload);
      if (ok) {
        _toast('Asset updated successfully');
        // Refresh the currently viewed asset and the list in the background.
        await fetchAssetByCode(_editingAssetId.toString());
        loadAssets();
      }
      return ok;
    } catch (e) {
      _toast('Failed to update: $e', isError: true);
      return false;
    } finally {
      updatingAsset.value = false;
    }
  }

  void _resetNewAssetForm() {
    newAssetNameCtrl.clear();
    newAssetOwnerCtrl.clear();
    newAssetPriceCtrl.clear();
    newAssetTagNumberCtrl.clear();
    newAssetPurchaseOrderNumberCtrl.clear();
    selectedStatusId.value = null;
    selectedCategoryId.value = null;
    selectedDepartmentId.value = null;
    selectedBranchId.value = null;
    selectedBusinessUnitId.value = null;
    selectedTypeId.value = null;
    newAssetPurchaseDate.value = DateTime.now();
  }
}