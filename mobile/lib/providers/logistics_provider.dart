import 'package:flutter/material.dart';
import '../models/crop_lot_model.dart';
import '../models/logistics_bid_model.dart';
import '../services/logistics_service.dart';

class LogisticsProvider with ChangeNotifier {
  final LogisticsService _logisticsService = LogisticsService();
  List<CropLotModel> _availableLots = [];
  bool _isLoading = false;

  List<CropLotModel> get availableLots => _availableLots;
  bool get isLoading => _isLoading;

  Future<void> fetchAvailableLots() async {
    _isLoading = true;
    notifyListeners();

    _availableLots = await _logisticsService.getAvailableLots();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> submitBid({
    required int lotId,
    required double costPerKm,
    required int estimatedTime,
  }) async {
    _isLoading = true;
    notifyListeners();

    final bid = await _logisticsService.submitBid(
      lotId: lotId,
      costPerKm: costPerKm,
      estimatedTime: estimatedTime,
    );

    _isLoading = false;
    notifyListeners();
    return bid != null;
  }
}
