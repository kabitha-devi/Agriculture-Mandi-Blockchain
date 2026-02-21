class MandiPriceModel {
  final int id;
  final String mandiName;
  final String cropType;
  final double price;
  final double commissionPercent;
  final double handlingFee;
  final double distanceKm;

  MandiPriceModel({
    required this.id,
    required this.mandiName,
    required this.cropType,
    required this.price,
    required this.commissionPercent,
    required this.handlingFee,
    required this.distanceKm,
  });

  factory MandiPriceModel.fromJson(Map<String, dynamic> json) {
    return MandiPriceModel(
      id: json['id'],
      mandiName: json['mandi_name'],
      cropType: json['crop_type'],
      price: (json['price'] as num).toDouble(),
      commissionPercent: (json['commission_percent'] as num).toDouble(),
      handlingFee: (json['handling_fee'] as num).toDouble(),
      distanceKm: (json['distance_km'] as num).toDouble(),
    );
  }
}

class OptimizationResultModel {
  final String mandiName;
  final double pricePerUnit;
  final double distanceKm;
  final double transportCost;
  final double commission;
  final double handlingFee;
  final double grossRevenue;
  final double netProfit;
  final bool isBest;

  OptimizationResultModel({
    required this.mandiName,
    required this.pricePerUnit,
    required this.distanceKm,
    required this.transportCost,
    required this.commission,
    required this.handlingFee,
    required this.grossRevenue,
    required this.netProfit,
    required this.isBest,
  });

  factory OptimizationResultModel.fromJson(Map<String, dynamic> json) {
    return OptimizationResultModel(
      mandiName: json['mandi_name'],
      pricePerUnit: (json['price_per_unit'] as num).toDouble(),
      distanceKm: (json['distance_km'] as num).toDouble(),
      transportCost: (json['transport_cost'] as num).toDouble(),
      commission: (json['commission'] as num).toDouble(),
      handlingFee: (json['handling_fee'] as num).toDouble(),
      grossRevenue: (json['gross_revenue'] as num).toDouble(),
      netProfit: (json['net_profit'] as num).toDouble(),
      isBest: json['is_best'] ?? false,
    );
  }
}
