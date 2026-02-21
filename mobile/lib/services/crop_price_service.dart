import 'dart:convert';
import 'package:http/http.dart' as http;

class CropPriceService {
  // Mock data for demo - In production, use real API like Agmarknet
  static const Map<String, Map<String, dynamic>> mockPrices = {
    'wheat': {'price': 2500, 'unit': 'quintal', 'market': 'Delhi Mandi'},
    'rice': {'price': 3000, 'unit': 'quintal', 'market': 'Mumbai Mandi'},
    'cotton': {'price': 6500, 'unit': 'quintal', 'market': 'Gujarat Mandi'},
    'sugarcane': {'price': 350, 'unit': 'quintal', 'market': 'UP Mandi'},
    'maize': {'price': 2000, 'unit': 'quintal', 'market': 'Karnataka Mandi'},
    'soybean': {'price': 4500, 'unit': 'quintal', 'market': 'MP Mandi'},
    'potato': {'price': 1200, 'unit': 'quintal', 'market': 'Punjab Mandi'},
    'onion': {'price': 2500, 'unit': 'quintal', 'market': 'Nashik Mandi'},
    'tomato': {'price': 1800, 'unit': 'quintal', 'market': 'Bangalore Mandi'},
  };

  Future<List<Map<String, dynamic>>> searchCropPrices(String query) async {
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate API call
    
    if (query.isEmpty) return [];
    
    final results = <Map<String, dynamic>>[];
    mockPrices.forEach((crop, data) {
      if (crop.toLowerCase().contains(query.toLowerCase())) {
        results.add({
          'crop': crop,
          'price': data['price'],
          'unit': data['unit'],
          'market': data['market'],
        });
      }
    });
    
    return results;
  }

  Future<Map<String, dynamic>?> getCropPrice(String cropName) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final crop = cropName.toLowerCase();
    if (mockPrices.containsKey(crop)) {
      return {
        'crop': cropName,
        ...mockPrices[crop]!,
      };
    }
    return null;
  }
}
