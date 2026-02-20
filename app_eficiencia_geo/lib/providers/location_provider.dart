
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../services/geo_service.dart';

// 1. Service Provider
final geoServiceProvider = Provider<GeoService>((ref) => GeoService());

// 2. Target Location Provider (Fixed for demo - e.g., a specific point on campus)
final targetLocationProvider = Provider<Position>((ref) {
  // Example coordinates (Central Park, Loja, just as a placeholder or Campus UIDE)
  return Position(
    longitude: -79.2023, 
    latitude: -3.9931,
    timestamp: DateTime.now(),
    accuracy: 0,
    altitude: 0,
    heading: 0,
    speed: 0,
    speedAccuracy: 0, 
    altitudeAccuracy: 0, 
    headingAccuracy: 0,
  );
});

// 3. Current Location Stream Provider
final currentLocationProvider = StreamProvider<Position>((ref) async* {
  final service = ref.watch(geoServiceProvider);
  
  // Ensure permissions are granted before streaming
  final hasPermission = await service.checkPermission();
  if (!hasPermission) {
    throw Exception('Location permission denied');
  }

  yield* service.getPositionStream();
});

// 4. Distance Provider (Calculated reactive state)
final distanceProvider = Provider<double?>((ref) {
  final currentAsync = ref.watch(currentLocationProvider);
  final target = ref.watch(targetLocationProvider);

  return currentAsync.when(
    data: (current) {
      return Geolocator.distanceBetween(
        current.latitude,
        current.longitude,
        target.latitude,
        target.longitude,
      );
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// 5. Proximity Status Provider (Logic)
final isInProximityProvider = Provider<bool>((ref) {
  final distance = ref.watch(distanceProvider);
  return distance != null && distance < 50.0; // 50 meters threshold
});

// 6. Lazy Loader for 3D Assets (Simulated)
// Defines the state of the asset: 'initial', 'loading', 'loaded'
enum AssetState { initial, loading, loaded }

class AssetLoaderNotifier extends Notifier<AssetState> {
  @override
  AssetState build() {
    return AssetState.initial;
  }

  Future<void> loadResources() async {
    if (state != AssetState.initial) return; // Prevent double loading

    state = AssetState.loading;
    // Simulate network delay for download
    await Future.delayed(const Duration(seconds: 3)); 
    state = AssetState.loaded;
  }

  void reset() {
    state = AssetState.initial;
  }
}

final assetLoaderProvider = NotifierProvider<AssetLoaderNotifier, AssetState>(() {
  return AssetLoaderNotifier();
});

// 7. Logic Binder: Automatically trigger load when in proximity
// We can use a provider creating a listener or handle this in the UI/ViewModel.
// For clean architecture, let's keep it reactive in the UI or a logical controller.
