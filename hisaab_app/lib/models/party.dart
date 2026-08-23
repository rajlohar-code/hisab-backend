class PartyModel {
  final String id;
  final String name;
  final String type;
  final String? phone;
  final String? notes;
  final String? salaryType;
  final double dailyRate;
  final double monthlyRate;
  final String? suppliesItem;

  PartyModel({
    required this.id,
    required this.name,
    required this.type,
    this.phone,
    this.notes,
    this.salaryType,
    this.dailyRate = 0.0,
    this.monthlyRate = 0.0,
    this.suppliesItem,
  });

  factory PartyModel.fromJson(Map<String, dynamic> json) {
    return PartyModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'customer',
      phone: json['phone'],
      notes: json['notes'],
      salaryType: json['salary_type'],
      dailyRate: (json['daily_rate'] ?? 0.0).toDouble(),
      monthlyRate: (json['monthly_rate'] ?? 0.0).toDouble(),
      suppliesItem: json['supplies_item'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'phone': phone,
      'notes': notes,
      'salary_type': salaryType,
      'daily_rate': dailyRate,
      'monthly_rate': monthlyRate,
      'supplies_item': suppliesItem,
    };
  }
}
