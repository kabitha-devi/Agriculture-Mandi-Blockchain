import 'package:flutter/material.dart';
import '../models/crop_lot_model.dart';
import '../services/farmer_service.dart';

class FarmerProvider with ChangeNotifier {
  final FarmerService _farmerService = FarmerService();
  List<CropLotModel> _myLots = [];
  bool _isLoading = false;

  List<CropLotModel> get myLots => _myLots;
  bool get isLoading => _isLoading;

  Future<void> fetchMyLots() async {
    _isLoading = true;
    notifyListeners();

    _myLots = await _farmerService.getMyLots();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addLot({
    required String cropType,
    required double quantity,
    String? grade,
    String? location,
    required bool storageAvailable,
  }) async {
    _isLoading = true;
    notifyListeners();

    final newLot = await _farmerService.createLot(
      cropType: cropType,
      quantity: quantity,
      grade: grade,
      location: location,
      storageAvailable: storageAvailable,
    );

    if (newLot != null) {
      _myLots.insert(0, newLot);
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}
