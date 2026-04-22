// ignore_for_file: prefer_const_literals_to_create_immutables

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class SearchPlaces extends StatefulWidget {
  const SearchPlaces({super.key});

  @override
  State<SearchPlaces> createState() => _SearchPlacesState();
}

class _SearchPlacesState extends State<SearchPlaces> {
  GoogleMapController? mapController;
  Set<Marker> markers = {};
  StreamSubscription<Position>? positionStream;
  LatLng? currentLocation;

  final String googleAPIKey = "AIzaSyCkEVy4bVoK0nNd8uNP1EWESW-dyXTbRZs";

  final TextEditingController searchController = TextEditingController();
  List<dynamic> searchResults = [];

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  /// ✅✅✅ LOCATION PERMISSION + LIVE LOCATION
  Future<void> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied)
        return;
    }

    positionStream = Geolocator.getPositionStream().listen((Position position) {
      currentLocation = LatLng(position.latitude, position.longitude);

      markers.removeWhere((m) => m.markerId.value == 'me');

      markers.add(
        Marker(
          markerId: const MarkerId('me'),
          position: currentLocation!,
          infoWindow: const InfoWindow(title: "My Location"),
        ),
      );

      mapController?.animateCamera(CameraUpdate.newLatLng(currentLocation!));

      setState(() {});
    });
  }

  /// ✅✅✅ GOOGLE SEARCH API
  Future<void> _searchPlace(String input) async {
    print(input);
    if (input.isEmpty) {
      setState(() => searchResults.clear());
      return;
    }

    final url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$googleAPIKey";

    final response = await http.get(Uri.parse(url));
    print(response.body);
    final data = json.decode(response.body);

    if (data['status'] == "OK") {
      setState(() {
        searchResults = data['predictions'];
      });
    } else {
      debugPrint("❌ Google API Error: ${data['status']}");
    }
  }

  /// ✅✅✅ PLACE SELECT FUNCTION
  Future<void> _selectPlace(String placeId) async {
    final url =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$googleAPIKey";

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    final location = data['result']['geometry']['location'];

    LatLng latLng = LatLng(location['lat'], location['lng']);

    markers.removeWhere((m) => m.markerId.value == 'dest');

    markers.add(
      Marker(
        markerId: const MarkerId("dest"),
        position: latLng,
        infoWindow: const InfoWindow(title: "Destination"),
      ),
    );

    mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 15));

    setState(() {
      searchResults.clear();
      searchController.clear();
    });
  }

  @override
  void dispose() {
    positionStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    LatLng initialCamera =
        currentLocation ?? const LatLng(33.6844, 73.0479); // Islamabad

    return Scaffold(
      body: Stack(
        children: [
          /// ✅✅✅ MAP
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: initialCamera,
              zoom: 13,
            ),
            onMapCreated: (controller) => mapController = controller,
            markers: markers,
            myLocationEnabled: true,
          ),

          /// ✅✅✅ SEARCH UI
          Positioned(
            top: 50,
            left: 10,
            right: 10,
            child: Column(
              children: [
                TextField(
                  controller: searchController,
                  onChanged: _searchPlace,
                  decoration: InputDecoration(
                    hintText: "Search location...",
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                /// ✅✅✅ SUGGESTION LIST
                if (searchResults.isNotEmpty)
                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListView.builder(
                      itemCount: searchResults.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(searchResults[index]['description']),
                          onTap: () =>
                              _selectPlace(searchResults[index]['place_id']),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
