class AssetModel {
  final String id;
  final String assetName;
  final String? codeOrSerial;
  final String? currentPartyName;
  final String? currentSiteName;
  final String status;
  final String? notes;

  AssetModel({
    required this.id,
    required this.assetName,
    this.codeOrSerial,
    this.currentPartyName,
    this.currentSiteName,
    this.status = 'available',
    this.notes,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'] ?? '',
      assetName: json['asset_name'] ?? '',
      codeOrSerial: json['code_or_serial'],
      currentPartyName: json['current_party_name'],
      currentSiteName: json['current_site_name'],
      status: json['status'] ?? 'available',
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'asset_name': assetName,
      'code_or_serial': codeOrSerial,
      'current_party_name': currentPartyName,
      'current_site_name': currentSiteName,
      'status': status,
      'notes': notes,
    };
  }
}
