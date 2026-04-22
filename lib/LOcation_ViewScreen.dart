import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

class LocationViewScreen extends StatefulWidget {
  final double lat;
  final double lng;
  final String placeName;

  const LocationViewScreen({
    Key? key,
    required this.lat,
    required this.lng,
    required this.placeName,
  }) : super(key: key);

  @override
  State<LocationViewScreen> createState() => _LocationViewScreenState();
}

class _LocationViewScreenState extends State<LocationViewScreen> {
  GoogleMapController? mapController;
  Set<Marker> markers = {};
  LatLng? currentLocation;
  StreamSubscription<Position>? positionStream;

  @override
  void initState() {
    super.initState();
    _addSelectedMarker();
    _trackUserLocation();
  }

  // Add marker for selected place
  void _addSelectedMarker() {
    markers.add(
      Marker(
        markerId: MarkerId("selected"),
        position: LatLng(widget.lat, widget.lng),
        infoWindow: InfoWindow(title: widget.placeName),
      ),
    );
  }

  // Track user location continuously
  void _trackUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied)
        return;
    }

    positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        ).listen((Position position) {
          setState(() {
            currentLocation = LatLng(position.latitude, position.longitude);
          });
        });
  }

  @override
  void dispose() {
    positionStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    LatLng initialCamera = LatLng(widget.lat, widget.lng);

    return Scaffold(
      appBar: AppBar(title: Text(widget.placeName)),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: initialCamera, zoom: 16),
        markers: markers,
        myLocationEnabled: true, // ✅ Blue dot
        myLocationButtonEnabled: true, // ✅ Google location button
        onMapCreated: (controller) {
          mapController = controller;
        },
      ),
    );
  }
}
