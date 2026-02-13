import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RealTimeLocationScreen(),
    );
  }
}

class RealTimeLocationScreen extends StatefulWidget {
  const RealTimeLocationScreen({super.key});

  @override
  State<RealTimeLocationScreen> createState() =>
      _RealTimeLocationScreenState();
}

class _RealTimeLocationScreenState extends State<RealTimeLocationScreen> {
  GoogleMapController? _mapController;
  LatLng? _currentLatLng;
  LatLng? _previousLatLng;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _determinePosition();
    _startRealTimeTracking();
  }

  Future<void> _determinePosition() async {
    await Geolocator.requestPermission();

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    _updateLocation(position);
  }

  void _startRealTimeTracking() {
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      _updateLocation(position);
    });
  }

  void _updateLocation(Position position) {
    setState(() {
      _previousLatLng = _currentLatLng;
      _currentLatLng = LatLng(position.latitude, position.longitude);

      _markers.clear();

      _markers.add(
        Marker(
          markerId: const MarkerId("current_location"),
          position: _currentLatLng!,
          infoWindow: InfoWindow(
            title: "My Current Location",
            snippet: "${position.latitude}, ${position.longitude}",
          ),
        ),
      );

      if (_previousLatLng != null) {
        _polylines.add(
          Polyline(
            polylineId: const PolylineId("route"),
            points: [_previousLatLng!, _currentLatLng!],
            width: 5,
          ),
        );
      }
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_currentLatLng!, 17),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Real-Time Location Tracker"),
        backgroundColor: Colors.blue,
      ),
      body: _currentLatLng == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentLatLng!,
                zoom: 15,
              ),
              markers: _markers,
              polylines: _polylines,
              myLocationEnabled: true,
              onMapCreated: (controller) {
                _mapController = controller;
              },
            ),
    );
  }
}
