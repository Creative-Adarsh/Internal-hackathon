import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationService {
  const LocationService();

  static const LatLng defaultFallbackLocation = LatLng(30.2692, 78.0415);

  /// Checks if location services are enabled and requests permission if needed.
  Future<bool> requestPermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('Location permission error: $e');
      return false;
    }
  }

  /// Fetches the current real-time GPS location. Falls back gracefully if unavailable.
  Future<LatLng> getCurrentPosition() async {
    try {
      final hasPermission = await requestPermission();
      if (!hasPermission) {
        return defaultFallbackLocation;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      debugPrint('Error getting current location: $e');
      return defaultFallbackLocation;
    }
  }

  /// Streams real-time live position updates as the user moves.
  Stream<LatLng> getLiveLocationStream() {
    late StreamController<LatLng> controller;
    StreamSubscription<Position>? subscription;

    controller = StreamController<LatLng>(
      onListen: () async {
        final hasPermission = await requestPermission();
        if (!hasPermission) {
          controller.add(defaultFallbackLocation);
          return;
        }

        try {
          final initial = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 8),
            ),
          );
          controller.add(LatLng(initial.latitude, initial.longitude));
        } catch (_) {
          controller.add(defaultFallbackLocation);
        }

        subscription = Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen(
          (position) {
            controller.add(LatLng(position.latitude, position.longitude));
          },
          onError: (dynamic error) {
            debugPrint('Live location stream error: $error');
          },
        );
      },
      onCancel: () {
        subscription?.cancel();
      },
    );

    return controller.stream;
  }

  /// Formats distance between two points in meters or kilometers.
  static String formatDistance(LatLng from, LatLng to) {
    const distance = Distance();
    final meters = distance.as(LengthUnit.Meter, from, to);
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    final km = meters / 1000.0;
    return '${km.toStringAsFixed(1)} km';
  }
}
