class CropLotModel {
  final int id;
  final int farmerId;
  final String cropType;
  final double quantity;
  final String? qualityGrade;
  final String? location;
  final bool storageAvailable;
  final DateTime createdAt;

  CropLotModel({
    required this.id,
    required this.farmerId,
    required this.cropType,
    required this.quantity,
    this.qualityGrade,
    this.location,
    required this.storageAvailable,
    required this.createdAt,
  });

  factory CropLotModel.fromJson(Map<String, dynamic> json) {
    return CropLotModel(
      id: json['id'],
      farmerId: json['farmer_id'],
      cropType: json['crop_type'],
      quantity: (json['quantity'] as num).toDouble(),
      qualityGrade: json['quality_grade'],
      location: json['location'],
      storageAvailable: json['storage_available'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmer_id': farmerId,
      'crop_type': cropType,
      'quantity': quantity,
      'quality_grade': qualityGrade,
      'location': location,
      'storage_available': storageAvailable,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
