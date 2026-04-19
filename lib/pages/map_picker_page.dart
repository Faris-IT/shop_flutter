import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class MapPickerPage extends StatefulWidget {
  const MapPickerPage({super.key});

  @override
  State<MapPickerPage> createState() => _MapPickerPageState();
}

class _MapPickerPageState extends State<MapPickerPage> {
  LatLng selectedLocation = LatLng(-6.2, 106.816666); // default Jakarta
  String address = "Pilih lokasi...";
  
  // Tambahkan controller
  final MapController _mapController = MapController();

  // Fungsi untuk mendapatkan lokasi current
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // cek GPS aktif atau tidak
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    // cek permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    // ambil posisi
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    final userLocation = LatLng(position.latitude, position.longitude);

    setState(() {
      selectedLocation = userLocation;
    });

    // Move map ke lokasi user
    _mapController.move(userLocation, 15);
    
    _getAddress(userLocation);
  }

  Future<void> _getAddress(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks.first;

      setState(() {
        address = "${place.street}, ${place.locality}, ${place.administrativeArea}";
      });
    } catch (e) {
      setState(() {
        address = "Gagal mendapatkan alamat";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _getCurrentLocation(); // Ambil lokasi user saat init
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Lokasi')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController, // Tambahkan controller
            options: MapOptions(
              initialCenter: selectedLocation,
              initialZoom: 15,
              onTap: (tapPosition, point) {
                setState(() {
                  selectedLocation = point;
                });
                _getAddress(point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.example.faris_store',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: selectedLocation,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_on,
                      size: 40,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ================= INFO ALAMAT =================
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(address),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      // ✅ Kembalikan Map lengkap dengan alamat dan koordinat
                      final result = {
                        "address": address,
                        "lat": selectedLocation.latitude,
                        "lng": selectedLocation.longitude,
                      };
                      Navigator.pop(context, result);
                    },
                    child: const Text('Gunakan Lokasi Ini'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}