import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/crop_lot_model.dart';

class FarmerService {
  static const String baseUrl = 'http://127.0.0.1:8000';
  final _storage = const FlutterSecureStorage();

  Future<List<CropLotModel>> getMyLots() async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return [];

    final response = await http.get(
      Uri.parse('$baseUrl/farmer/lots'),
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

  Future<CropLotModel?> createLot({
    required String cropType,
    required double quantity,
    String? grade,
    String? location,
    required bool storageAvailable,
  }) async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return null;

    final response = await http.post(
      Uri.parse('$baseUrl/farmer/lots'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'crop_type': cropType,
        'quantity': quantity,
        'quality_grade': grade,
        'location': location,
        'storage_available': storageAvailable,
      }),
    );

    if (response.statusCode == 200) {
      return CropLotModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }
}
