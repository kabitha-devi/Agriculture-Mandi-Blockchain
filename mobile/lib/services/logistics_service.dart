import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/crop_lot_model.dart';
import '../models/logistics_bid_model.dart';

class LogisticsService {
  static const String baseUrl = 'http://127.0.0.1:8000';
  final _storage = const FlutterSecureStorage();

  Future<List<CropLotModel>> getAvailableLots() async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return [];

    final response = await http.get(
      Uri.parse('$baseUrl/logistics/lots'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => CropLotModel.fromJson(item)).toList();
    }
    return [];
  }

  Future<LogisticsBidModel?> submitBid({
    required int lotId,
    required double costPerKm,
    required int estimatedTime,
  }) async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return null;

    final response = await http.post(
      Uri.parse('$baseUrl/logistics/bid'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'lot_id': lotId,
        'cost_per_km': costPerKm,
        'estimated_time': estimatedTime,
      }),
    );

    if (response.statusCode == 200) {
      return LogisticsBidModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<List<LogisticsBidModel>> getBidsForLot(int lotId) async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return [];

    final response = await http.get(
      Uri.parse('$baseUrl/logistics/bids/$lotId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => LogisticsBidModel.fromJson(item)).toList();
    }
    return [];
  }
}
