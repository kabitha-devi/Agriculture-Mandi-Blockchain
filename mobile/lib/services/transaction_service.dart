import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/transaction_model.dart';

class TransactionService {
  static const String baseUrl = 'http://127.0.0.1:8000';
  final storage = const FlutterSecureStorage();

  Future<String?> _getToken() async {
    return await storage.read(key: 'jwt_token');
  }

  Future<BestOfferModel> getBestOffer(int lotId) async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/transaction/best-offer/$lotId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return BestOfferModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to get best offer: ${response.body}');
    }
  }

  Future<TransactionModel> acceptTransaction(int lotId) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/transaction/accept/$lotId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return TransactionModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to accept transaction: ${response.body}');
    }
  }

  Future<List<TransactionModel>> getTransactionHistory() async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/transaction/history'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => TransactionModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to get transaction history: ${response.body}');
    }
  }

  Future<TransactionModel> getTransaction(int transactionId) async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/transaction/$transactionId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return TransactionModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to get transaction: ${response.body}');
    }
  }

  Future<void> updateTransactionStatus(int transactionId, String status) async {
    final token = await _getToken();
    final response = await http.patch(
      Uri.parse('$baseUrl/transaction/$transactionId/status?status=$status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update transaction status: ${response.body}');
    }
  }
}
