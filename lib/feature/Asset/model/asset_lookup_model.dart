class AssetLookupItem {
  final int id;
  final String name;
  final String? code;

  AssetLookupItem({
    required this.id,
    required this.name,
    this.code,
  });

  factory AssetLookupItem.fromJson(Map<String, dynamic> json) {
    return AssetLookupItem(
      id: json['id'] as int,
      name: json['name'] as String? ?? json['displayName'] as String? ?? 'Unknown',
      code: json['code'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
    };
  }
}