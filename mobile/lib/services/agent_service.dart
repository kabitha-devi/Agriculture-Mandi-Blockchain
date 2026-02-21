import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/crop_lot_model.dart';
import '../models/mandi_bid_model.dart';

class AgentService {
  static const String baseUrl = 'http://127.0.0.1:8000';
  final _storage = const FlutterSecureStorage();

  Future<List<CropLotModel>> getOpenLots() async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return [];

    final response = await http.get(
      Uri.parse('$baseUrl/agent/lots'),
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

  Future<MandiBidModel?> submitBid({
    required int lotId,
    required double commissionPercent,
    required double handlingFee,
  }) async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return null;

    final response = await http.post(
      Uri.parse('$baseUrl/agent/bid'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'lot_id': lotId,
        'commission_percent': commissionPercent,
        'handling_fee': handlingFee,
      }),
    );

    if (response.statusCode == 200) {
      return MandiBidModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<List<MandiBidModel>> getBidsForLot(int lotId) async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return [];

    final response = await http.get(
      Uri.parse('$baseUrl/agent/bids/$lotId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => MandiBidModel.fromJson(item)).toList();
    }
    return [];
  }
}
