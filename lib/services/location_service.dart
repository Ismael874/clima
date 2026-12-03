import 'dart:async';

import 'package:geolocator/geolocator.dart';

class UbicacionException implements Exception {
  final String mensaje;
  UbicacionException(this.mensaje);
  @override
  String toString() => mensaje;
}

/// Obtiene la posición GPS del dispositivo. El GPS no necesita internet.
class LocationService {
  LocationService._();

  static Future<Position> actual() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw UbicacionException(
          'El GPS está desactivado. Actívalo o escribe la ubicación como texto.');
    }
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied ||
        permiso == LocationPermission.deniedForever) {
      throw UbicacionException(
          'Sin permiso de ubicación. Puedes escribir el lugar como texto.');
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 25),
        ),
      );
    } on TimeoutException {
      final ultima = await Geolocator.getLastKnownPosition();
      if (ultima != null) return ultima;
      throw UbicacionException(
          'No hubo señal GPS a tiempo. Intenta a cielo abierto o escribe el lugar.');
    }
  }
}
