class LabourModel {
  final String id;
  final String name;
  final String? phone;
  final String rateType; // 'daily' | 'monthly'
  final double dailyRate;
  final double monthlyRate;
  final String status; // 'active' | 'gaon' | 'inactive'
  final String? notes;

  LabourModel({
    required this.id,
    required this.name,
    this.phone,
    this.rateType = 'daily',
    this.dailyRate = 0.0,
    this.monthlyRate = 0.0,
    this.status = 'active',
    this.notes,
  });

  factory LabourModel.fromJson(Map<String, dynamic> json) {
    return LabourModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'],
      rateType: json['rate_type'] ?? 'daily',
      dailyRate: (json['daily_rate'] is num) ? (json['daily_rate'] as num).toDouble() : 0.0,
      monthlyRate: (json['monthly_rate'] is num) ? (json['monthly_rate'] as num).toDouble() : 0.0,
      status: json['status'] ?? 'active',
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'rate_type': rateType,
      'daily_rate': dailyRate,
      'monthly_rate': monthlyRate,
      'status': status,
      'notes': notes,
    };
  }
}
