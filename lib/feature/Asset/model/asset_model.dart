class AssetModel {
  final int id;
  final String number;
  final String assetCode;
  final String assetName;
  final String assetTagNumber;
  final int assetStatusId;
  final String assetStatus;
  final int assetCategoryId;
  final String assetCategory;
  final int? assetTypeId;
  final String assetType;
  final String owner;
  final String department;
  final String branch;
  final String businessUnit;
  final String location;
  final DateTime? purchaseDate;
  final num purchasePrice;
  final num actualValue;
  final String manufacturer;
  final String model;
  final String serialNumber;
  final int? productionYear;
  final DateTime? maintenanceDueDate;
  final DateTime? warrantyExpiryDate;
  final String description;
  final String images;
  final String qrCodePath;

  AssetModel({
    required this.id,
    required this.number,
    required this.assetCode,
    required this.assetName,
    required this.assetTagNumber,
    required this.assetStatusId,
    required this.assetStatus,
    required this.assetCategoryId,
    required this.assetCategory,
    this.assetTypeId,
    required this.assetType,
    required this.owner,
    required this.department,
    required this.branch,
    required this.businessUnit,
    required this.location,
    this.purchaseDate,
    required this.purchasePrice,
    required this.actualValue,
    required this.manufacturer,
    required this.model,
    required this.serialNumber,
    this.productionYear,
    this.maintenanceDueDate,
    this.warrantyExpiryDate,
    required this.description,
    required this.images,
    required this.qrCodePath,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String? value) {
      if (value == null || value.isEmpty) return null;
      return DateTime.tryParse(value);
    }

    return AssetModel(
      id: json['id'] ?? 0,
      number: json['number'] ?? '',
      assetCode: json['assetCode'] ?? '',
      assetName: json['assetName'] ?? '',
      assetTagNumber: json['assetTagNumber'] ?? '',
      assetStatusId: json['assetStatusId'] ?? 0,
      assetStatus: json['assetStatus'] ?? '',
      assetCategoryId: json['assetCategoryId'] ?? 0,
      assetCategory: json['assetCategory'] ?? '',
      assetTypeId: json['assetTypeId'],
      assetType: json['assetType'] ?? '',
      owner: json['owner'] ?? '',
      department: json['department'] ?? '',
      branch: json['branch'] ?? '',
      businessUnit: json['businessUnit'] ?? '',
      location: json['location'] ?? '',
      purchaseDate: parseDate(json['purchaseDate']),
      purchasePrice: json['purchasePrice'] ?? 0,
      actualValue: json['actualValue'] ?? 0,
      manufacturer: json['manufacturer'] ?? '',
      model: json['model'] ?? '',
      serialNumber: json['serialNumber'] ?? '',
      productionYear: json['productionYear'],
      maintenanceDueDate: parseDate(json['maintenanceDueDate']),
      warrantyExpiryDate: parseDate(json['warrantyExpiryDate']),
      description: json['description'] ?? '',
      images: json['images'] ?? '',
      qrCodePath: json['qrCodePath'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "number": number,
      "assetCode": assetCode,
      "assetName": assetName,
      "assetTagNumber": assetTagNumber,
      "assetStatusId": assetStatusId,
      "assetStatus": assetStatus,
      "assetCategoryId": assetCategoryId,
      "assetCategory": assetCategory,
      "assetTypeId": assetTypeId,
      "assetType": assetType,
      "owner": owner,
      "department": department,
      "branch": branch,
      "businessUnit": businessUnit,
      "location": location,
      "purchaseDate": purchaseDate?.toIso8601String(),
      "purchasePrice": purchasePrice,
      "actualValue": actualValue,
      "manufacturer": manufacturer,
      "model": model,
      "serialNumber": serialNumber,
      "productionYear": productionYear,
      "maintenanceDueDate": maintenanceDueDate?.toIso8601String(),
      "warrantyExpiryDate": warrantyExpiryDate?.toIso8601String(),
      "description": description,
      "images": images,
      "qrCodePath": qrCodePath,
    };
  }
}