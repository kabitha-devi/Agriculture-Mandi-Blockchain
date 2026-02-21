import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/optimization_model.dart';

class OptimizationService {
  static const String baseUrl = 'http://127.0.0.1:8000';
  final _storage = const FlutterSecureStorage();

  Future<List<OptimizationResultModel>> getOptimization(int lotId) async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return [];

    final response = await http.get(
      Uri.parse('$baseUrl/optimize/$lotId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => OptimizationResultModel.fromJson(item)).toList();
    }
    return [];
  }

  Future<List<MandiPriceModel>> getAllMandiPrices({String? cropType}) async {
    String url = '$baseUrl/optimize/mandi-prices';
    if (cropType != null) {
      url += '?crop_type=$cropType';
    }

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => MandiPriceModel.fromJson(item)).toList();
    }
    return [];
  }
}
