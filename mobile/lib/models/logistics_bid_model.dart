class LogisticsBidModel {
  final int id;
  final int lotId;
  final int providerId;
  final double costPerKm;
  final int estimatedTime;
  final DateTime createdAt;

  LogisticsBidModel({
    required this.id,
    required this.lotId,
    required this.providerId,
    required this.costPerKm,
    required this.estimatedTime,
    required this.createdAt,
  });

  factory LogisticsBidModel.fromJson(Map<String, dynamic> json) {
    return LogisticsBidModel(
      id: json['id'],
      lotId: json['lot_id'],
      providerId: json['provider_id'],
      costPerKm: (json['cost_per_km'] as num).toDouble(),
      estimatedTime: json['estimated_time'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lot_id': lotId,
      'provider_id': providerId,
      'cost_per_km': costPerKm,
      'estimated_time': estimatedTime,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
