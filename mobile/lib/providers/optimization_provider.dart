import 'package:flutter/material.dart';
import '../models/optimization_model.dart';
import '../services/optimization_service.dart';

class OptimizationProvider with ChangeNotifier {
  final OptimizationService _service = OptimizationService();
  List<OptimizationResultModel> _results = [];
  bool _isLoading = false;

  List<OptimizationResultModel> get results => _results;
  bool get isLoading => _isLoading;

  Future<void> fetchOptimization(int lotId) async {
    _isLoading = true;
    _results = [];
    notifyListeners();

    _results = await _service.getOptimization(lotId);

    _isLoading = false;
    notifyListeners();
  }
}
