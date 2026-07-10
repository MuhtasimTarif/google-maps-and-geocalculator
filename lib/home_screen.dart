import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../services/location_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();

  GoogleMapController? _mapController;

  Marker? _currentMarker;

  final Set<Polyline> _polylines = {};

  final List<LatLng> _routePoints = [];

  Timer? _timer;

  LatLng _currentPosition = const LatLng(23.8103, 90.4125);

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    bool granted = await _locationService.requestPermission();

    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Location permission denied"),
        ),
      );
      return;
    }

    _updateLocation();

    _timer = Timer.periodic(
      const Duration(seconds: 10),
          (_) => _updateLocation(),
    );
  }

  Future<void> _updateLocation() async {
    Position position = await _locationService.getCurrentLocation();

    LatLng newLocation = LatLng(
      position.latitude,
      position.longitude,
    );

    _routePoints.add(newLocation);

    setState(() {
      _currentPosition = newLocation;

      _currentMarker = Marker(
        markerId: const MarkerId("current"),
        position: newLocation,
        infoWindow: InfoWindow(
          title: "My Current Location",
          snippet:
          "${position.latitude}, ${position.longitude}",
        ),
      );

      _polylines.clear();

      _polylines.add(
        Polyline(
          polylineId: const PolylineId("route"),
          points: _routePoints,
          width: 5,
          color: Colors.blue,
        ),
      );
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        newLocation,
        17,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Real-Time Location Tracker"),
        centerTitle: true,
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _currentPosition,
          zoom: 16,
        ),
        onMapCreated: (controller) {
          _mapController = controller;
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        zoomControlsEnabled: true,
        markers: _currentMarker == null
            ? {}
            : {_currentMarker!},
        polylines: _polylines,
      ),
    );
  }
}