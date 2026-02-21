class MandiBidModel {
  final int id;
  final int lotId;
  final int agentId;
  final double commissionPercent;
  final double handlingFee;
  final DateTime createdAt;

  MandiBidModel({
    required this.id,
    required this.lotId,
    required this.agentId,
    required this.commissionPercent,
    required this.handlingFee,
    required this.createdAt,
  });

  factory MandiBidModel.fromJson(Map<String, dynamic> json) {
    return MandiBidModel(
      id: json['id'],
      lotId: json['lot_id'],
      agentId: json['agent_id'],
      commissionPercent: (json['commission_percent'] as num).toDouble(),
      handlingFee: (json['handling_fee'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'lot_id': lotId,
      'agent_id': agentId,
      'commission_percent': commissionPercent,
      'handling_fee': handlingFee,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
