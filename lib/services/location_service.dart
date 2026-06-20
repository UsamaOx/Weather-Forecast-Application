import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

Future<String> getCurrentCity() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return "Islamabad";
    }


    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return "Islamabad";
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return "Islamabad";
    }
    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low);
    final placemarks =
    await placemarkFromCoordinates(position.latitude, position.longitude);

    return placemarks.first.locality ?? "Islamabad";
  } catch (e) {
    print("Error getting location: $e");
    return "Islamabad";
  }

}
Future<String> getCurrentCityWeb() async {
  try {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low);

    print("Lat: ${position.latitude}, Lon: ${position.longitude}");

    return "Islamabad";
  } catch (e) {
    print("Error getting web location: $e");
    return "Islamabad";
  }
}
