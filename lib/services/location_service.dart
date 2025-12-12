import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    print("Checking if location service enabled...");
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("❌ Location service disabled.");
      throw Exception("Location services are disabled.");
    }

    print("Checking permission...");
    permission = await Geolocator.checkPermission();
    print("Initial permission: $permission");

    if (permission == LocationPermission.denied) {
      print("Requesting permission...");
      permission = await Geolocator.requestPermission();
      print("New permission: $permission");
    }

    if (permission == LocationPermission.deniedForever) {
      print("❌ Permission denied forever.");
      throw Exception("Location permissions permanently denied.");
    }

    print("Getting position...");
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    print("Location OK: ${pos.latitude}, ${pos.longitude}");

    return pos;
  }
}
