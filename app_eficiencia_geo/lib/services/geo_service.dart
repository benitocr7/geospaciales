
import 'package:geolocator/geolocator.dart';

class GeoService {
  /// Stream of location updates with specific settings for efficiency.
  Stream<Position> getPositionStream() {
    // LocationSettings tailored for efficiency:
    // - accuracy: low (sufficient for ~50m proximity detection, saves battery)
    // - distanceFilter: 10 (only notify if moved 10m)
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high, // Balanced for demo, 'low' might be too coarse for 50m
      distanceFilter: 10,
    );
    
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  /// Request permission and check service status
  Future<bool> checkPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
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
  }
}
