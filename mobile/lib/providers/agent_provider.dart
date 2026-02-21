import 'package:flutter/material.dart';
import '../models/crop_lot_model.dart';
import '../models/mandi_bid_model.dart';
import '../services/agent_service.dart';

class AgentProvider with ChangeNotifier {
  final AgentService _agentService = AgentService();
  List<CropLotModel> _openLots = [];
  bool _isLoading = false;

  List<CropLotModel> get openLots => _openLots;
  bool get isLoading => _isLoading;

  Future<void> fetchOpenLots() async {
    _isLoading = true;
    notifyListeners();

    _openLots = await _agentService.getOpenLots();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> submitBid({
    required int lotId,
    required double commissionPercent,
    required double handlingFee,
  }) async {
    _isLoading = true;
    notifyListeners();

    final bid = await _agentService.submitBid(
      lotId: lotId,
      commissionPercent: commissionPercent,
      handlingFee: handlingFee,
    );

    _isLoading = false;
    notifyListeners();
    return bid != null;
  }
}
