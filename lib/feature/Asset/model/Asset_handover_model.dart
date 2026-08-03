class AssetHandoverModel {
  final int id;
  final String number;
  final int assetId;
  final String assetNumber;
  final String assetName;
  final DateTime? handOverDate;
  final int handOverById;
  final String handOverBy;
  final int handOverToId;
  final String handOverTo;
  final String department;
  final String branch;
  final String remarks;

  AssetHandoverModel({
    required this.id,
    required this.number,
    required this.assetId,
    required this.assetNumber,
    required this.assetName,
    required this.handOverDate,
    required this.handOverById,
    required this.handOverBy,
    required this.handOverToId,
    required this.handOverTo,
    required this.department,
    required this.branch,
    required this.remarks,
  });

  factory AssetHandoverModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    final rawDate = json['handOverDate'];
    if (rawDate is String && rawDate.isNotEmpty) {
      parsedDate = DateTime.tryParse(rawDate);
    }

    return AssetHandoverModel(
      id: json['id'] ?? 0,
      number: json['number'] ?? '',
      assetId: json['assetId'] ?? 0,
      assetNumber: json['assetNumber'] ?? '',
      assetName: json['assetName'] ?? '',
      handOverDate: parsedDate,
      handOverById: json['handOverById'] ?? 0,
      handOverBy: json['handOverBy'] ?? '',
      handOverToId: json['handOverToId'] ?? 0,
      handOverTo: json['handOverTo'] ?? '',
      department: json['department'] ?? '',
      branch: json['branch'] ?? '',
      remarks: json['remarks'] ?? '',
    );
  }
}