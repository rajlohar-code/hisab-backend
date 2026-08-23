class SiteModel {
  final String id;
  final String name;
  final String? location;
  final String status;
  final String? notes;

  SiteModel({
    required this.id,
    required this.name,
    this.location,
    this.status = 'active',
    this.notes,
  });

  factory SiteModel.fromJson(Map<String, dynamic> json) {
    return SiteModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      location: json['location'],
      status: json['status'] ?? 'active',
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': location,
      'status': status,
      'notes': notes,
    };
  }
}
