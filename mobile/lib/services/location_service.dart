import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class LocationService {
  Future<Map<String, dynamic>?> getCurrentLocation() async {
    try {
      // For web, return mock location immediately
      if (kIsWeb) {
        await Future.delayed(const Duration(milliseconds: 500));
        return {
          'location': 'Delhi, India',
          'latitude': 28.7041,
          'longitude': 77.1025,
        };
      }

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return {
          'location': 'Location not available',
          'latitude': 0.0,
          'longitude': 0.0,
        };
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return {
            'location': 'Location permission denied',
            'latitude': 0.0,
            'longitude': 0.0,
          };
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return {
          'location': 'Location permission denied',
          'latitude': 0.0,
          'longitude': 0.0,
        };
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String location = 'Unknown';
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        location = '${place.locality ?? ''}, ${place.administrativeArea ?? ''}, ${place.country ?? ''}';
      }

      return {
        'location': location,
        'latitude': position.latitude,
        'longitude': position.longitude,
      };
    } catch (e) {
      return {
        'location': 'Delhi, India',
        'latitude': 28.7041,
        'longitude': 77.1025,
      };
    }
  }
}
