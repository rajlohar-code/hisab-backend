class EntryModel {
  final String id;
  final String date;
  final String type;
  final String? partyName;
  final String? siteName;
  final double amount;
  final String? assetName;
  final String? description;
  final String? category;
  final String status;
  final String source;
  final String? rawMessage;

  EntryModel({
    required this.id,
    required this.date,
    required this.type,
    this.partyName,
    this.siteName,
    required this.amount,
    this.assetName,
    this.description,
    this.category,
    required this.status,
    required this.source,
    this.rawMessage,
  });

  factory EntryModel.fromJson(Map<String, dynamic> json) {
    return EntryModel(
      id: json['id'] ?? '',
      date: json['date'] ?? '',
      type: json['type'] ?? 'expense',
      partyName: json['party_name'],
      siteName: json['site_name'],
      amount: (json['amount'] is num) ? (json['amount'] as num).toDouble() : 0.0,
      assetName: json['asset_name'],
      description: json['description'],
      category: json['category'],
      status: json['status'] ?? 'pending',
      source: json['source'] ?? 'manual',
      rawMessage: json['raw_message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'type': type,
      'party_name': partyName,
      'site_name': siteName,
      'amount': amount,
      'asset_name': assetName,
      'description': description,
      'category': category,
      'status': status,
      'source': source,
      'raw_message': rawMessage,
    };
  }
}
