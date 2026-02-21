class TransactionModel {
  final int id;
  final int lotId;
  final int? selectedMandi;
  final int? selectedLogistics;
  final double? finalProfit;
  final String status;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.lotId,
    this.selectedMandi,
    this.selectedLogistics,
    this.finalProfit,
    required this.status,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      lotId: json['lot_id'],
      selectedMandi: json['selected_mandi'],
      selectedLogistics: json['selected_logistics'],
      finalProfit: json['final_profit']?.toDouble(),
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class BestOfferModel {
  final int lotId;
  final String cropType;
  final double quantity;
  final double mandiPrice;
  final double grossRevenue;
  final BestMandiBid bestMandiBid;
  final BestLogisticsBid bestLogisticsBid;
  final double totalCosts;
  final double finalProfit;

  BestOfferModel({
    required this.lotId,
    required this.cropType,
    required this.quantity,
    required this.mandiPrice,
    required this.grossRevenue,
    required this.bestMandiBid,
    required this.bestLogisticsBid,
    required this.totalCosts,
    required this.finalProfit,
  });

  factory BestOfferModel.fromJson(Map<String, dynamic> json) {
    return BestOfferModel(
      lotId: json['lot_id'],
      cropType: json['crop_type'],
      quantity: json['quantity'].toDouble(),
      mandiPrice: json['mandi_price'].toDouble(),
      grossRevenue: json['gross_revenue'].toDouble(),
      bestMandiBid: BestMandiBid.fromJson(json['best_mandi_bid']),
      bestLogisticsBid: BestLogisticsBid.fromJson(json['best_logistics_bid']),
      totalCosts: json['total_costs'].toDouble(),
      finalProfit: json['final_profit'].toDouble(),
    );
  }
}

class BestMandiBid {
  final int bidId;
  final int agentId;
  final double commissionPercent;
  final double handlingFee;
  final double totalCost;

  BestMandiBid({
    required this.bidId,
    required this.agentId,
    required this.commissionPercent,
    required this.handlingFee,
    required this.totalCost,
  });

  factory BestMandiBid.fromJson(Map<String, dynamic> json) {
    return BestMandiBid(
      bidId: json['bid_id'],
      agentId: json['agent_id'],
      commissionPercent: json['commission_percent'].toDouble(),
      handlingFee: json['handling_fee'].toDouble(),
      totalCost: json['total_cost'].toDouble(),
    );
  }
}

class BestLogisticsBid {
  final int bidId;
  final int providerId;
  final double costPerKm;
  final int estimatedTime;
  final double totalCost;

  BestLogisticsBid({
    required this.bidId,
    required this.providerId,
    required this.costPerKm,
    required this.estimatedTime,
    required this.totalCost,
  });

  factory BestLogisticsBid.fromJson(Map<String, dynamic> json) {
    return BestLogisticsBid(
      bidId: json['bid_id'],
      providerId: json['provider_id'],
      costPerKm: json['cost_per_km'].toDouble(),
      estimatedTime: json['estimated_time'],
      totalCost: json['total_cost'].toDouble(),
    );
  }
}
