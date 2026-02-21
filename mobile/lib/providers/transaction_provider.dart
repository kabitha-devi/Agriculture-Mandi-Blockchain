import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class TransactionProvider with ChangeNotifier {
  final TransactionService _service = TransactionService();

  BestOfferModel? _bestOffer;
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _error;

  BestOfferModel? get bestOffer => _bestOffer;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchBestOffer(int lotId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bestOffer = await _service.getBestOffer(lotId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> acceptTransaction(int lotId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.acceptTransaction(lotId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchTransactionHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _transactions = await _service.getTransactionHistory();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateStatus(int transactionId, String status) async {
    try {
      await _service.updateTransactionStatus(transactionId, status);
      await fetchTransactionHistory();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
