import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

enum LocationError {
  servicesDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  failed,
}

class LocationException implements Exception {
  final LocationError error;
  final String message;

  const LocationException(this.error, this.message);

  @override
  String toString() => 'LocationException: $message';
}

class LocationService {
  static const Duration _timeout = Duration(seconds: 15);

  Future<(String address, double lat, double lng)> getCurrentAddress() async {
    try {
      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw const LocationException(
          LocationError.servicesDisabled,
          'Location services are disabled. Please enable GPS.',
        );
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw const LocationException(
            LocationError.permissionDenied,
            'Location permission denied. Please grant location access.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw const LocationException(
          LocationError.permissionDeniedForever,
          'Location permission permanently denied. Please enable in app settings.',
        );
      }

      // Get current position with timeout
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: _timeout,
      ).timeout(
        _timeout,
        onTimeout: () => throw const LocationException(
          LocationError.timeout,
          'Location request timed out. Please try again.',
        ),
      );

      // Get address from coordinates
      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        ).timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw const LocationException(
            LocationError.timeout,
            'Address lookup timed out.',
          ),
        );

        if (placemarks.isEmpty) {
          throw const LocationException(
            LocationError.failed,
            'No address found for your location.',
          );
        }

        final place = placemarks.first;
        
        // Build address safely with null checks
        final parts = <String>[];
        
        if (place.street?.isNotEmpty == true) parts.add(place.street!);
        if (place.locality?.isNotEmpty == true) parts.add(place.locality!);
        if (place.administrativeArea?.isNotEmpty == true) {
          parts.add(place.administrativeArea!);
        }
        if (place.postalCode?.isNotEmpty == true) parts.add(place.postalCode!);

        final address = parts.isNotEmpty 
            ? parts.join(', ')
            : 'Unknown location (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})';

        return (address, position.latitude, position.longitude);
      } catch (e) {
        // If geocoding fails, return coordinates as fallback
        return (
          'Location: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
          position.latitude,
          position.longitude,
        );
      }
    } catch (e) {
      if (e is LocationException) rethrow;
      throw LocationException(
        LocationError.failed,
        'Failed to get location: ${e.toString()}',
      );
    }
  }

  /// Check if location services are available and permissions granted
  Future<bool> isLocationAvailable() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      final permission = await Geolocator.checkPermission();
      return permission != LocationPermission.denied &&
             permission != LocationPermission.deniedForever;
    } catch (_) {
      return false;
    }
  }

  /// Get user-friendly error message for location errors
  static String getErrorMessage(LocationError error) {
    switch (error) {
      case LocationError.servicesDisabled:
        return 'Location services are disabled. Please enable GPS in your device settings.';
      case LocationError.permissionDenied:
        return 'Location permission is required. Please grant location access when prompted.';
      case LocationError.permissionDeniedForever:
        return 'Location permission was permanently denied. Please enable it in app settings.';
      case LocationError.timeout:
        return 'Location request timed out. Please check your GPS signal and try again.';
      case LocationError.failed:
        return 'Failed to get location. Please ensure you have a clear view of the sky.';
    }
  }
}
