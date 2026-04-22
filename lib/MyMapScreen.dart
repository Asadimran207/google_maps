// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:http/http.dart' as http;

// class MyMapScreen extends StatefulWidget {
//   const MyMapScreen({super.key});

//   @override
//   State<MyMapScreen> createState() => _MyMapScreenState();
// }

// class _MyMapScreenState extends State<MyMapScreen> {
//   final Completer<GoogleMapController> _controller = Completer();

//   static const LatLng bwpLocation = LatLng(29.3956, 71.6836);

//   static const CameraPosition _initialPosition = CameraPosition(
//     target: bwpLocation,
//     zoom: 14,
//   );

//   final Set<Marker> _markers = {};

//   final String apiKey = "AIzaSyCkEVy4bVoK0nNd8uNP1EWESW-dyXTbRZs";

//   @override
//   void initState() {
//     super.initState();
//     fetchPlaces();
//   }

//   Future<void> fetchPlaces() async {
//     List<String> types = ["hospital", "pharmacy", "restaurant"];

//     for (String type in types) {
//       final url = Uri.parse(
//         "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
//         "?location=${bwpLocation.latitude},${bwpLocation.longitude}"
//         "&radius=3000"
//         "&type=$type"
//         "&key=$apiKey",
//       );

//       try {
//         final response = await http.get(url);
//         final data = json.decode(response.body);

//         if (data["status"] == "OK") {
//           for (var place in data["results"]) {
//             final lat = place["geometry"]["location"]["lat"];
//             final lng = place["geometry"]["location"]["lng"];

//             _markers.add(
//               Marker(
//                 markerId: MarkerId(place["place_id"]),
//                 position: LatLng(lat, lng),
//                 infoWindow: InfoWindow(
//                   title: place["name"],
//                   snippet: type.toUpperCase(),
//                 ),
//                 icon: BitmapDescriptor.defaultMarkerWithHue(
//                   type == "hospital"
//                       ? BitmapDescriptor.hueRed
//                       : type == "pharmacy"
//                       ? BitmapDescriptor.hueGreen
//                       : BitmapDescriptor.hueOrange,
//                 ),
//               ),
//             );
//           }
//         }
//       } catch (e) {
//         debugPrint("Error: $e");
//       }
//     }

//     if (!mounted) return;
//     setState(() {});
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Bahawalpur Map")),
//       body: GoogleMap(
//         initialCameraPosition: _initialPosition,
//         markers: _markers,
//         onMapCreated: (controller) => _controller.complete(controller),
//       ),
//       floatingActionButton: FloatingActionButton(
//         child: const Icon(Icons.location_on),
//         onPressed: () async {
//           final controller = await _controller.future;
//           controller.animateCamera(
//             CameraUpdate.newCameraPosition(_initialPosition),
//           );
//         },
//       ),
//     );
//   }
// }
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class MyMapScreen extends StatefulWidget {
  const MyMapScreen({super.key});

  @override
  State<MyMapScreen> createState() => _MyMapScreenState();
}

class _MyMapScreenState extends State<MyMapScreen> {
  final Completer<GoogleMapController> _controller = Completer();

  final String apiKey = "AIzaSyCkEVy4bVoK0nNd8uNP1EWESW-dyXTbRZs";

  static const LatLng bwpLocation = LatLng(29.3956, 71.6836);

  LatLng? currentLocation;

  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _suggestions = [];
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    getCurrentLocation();
  }

  /// 📍 Get current location safely
  Future<void> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint("Location services are disabled.");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint("Location permission denied.");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint("Location permissions are permanently denied.");
      return;
    }

    try {
      final pos = await Geolocator.getCurrentPosition();
      currentLocation = LatLng(pos.latitude, pos.longitude);

      if (!mounted) return;

      // Add marker for current location
      _markers.add(
        Marker(
          markerId: const MarkerId("me"),
          position: currentLocation!,
          infoWindow: const InfoWindow(title: "You are here"),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );

      setState(() {});
    } catch (e) {
      debugPrint("Error getting location: $e");
    }
  }

  /// 🔎 AUTOCOMPLETE (Bahawalpur only)
  Future<void> searchPlaces(String input) async {
    if (input.isEmpty) {
      setState(() => _suggestions.clear());
      return;
    }

    final url = Uri.parse(
      "https://maps.googleapis.com/maps/api/place/autocomplete/json"
      "?input=$input"
      "&location=${bwpLocation.latitude},${bwpLocation.longitude}"
      "&radius=30000"
      "&strictbounds=true"
      "&key=$apiKey",
    );

    try {
      final res = await http.get(url);
      final data = json.decode(res.body);

      if (data["status"] == "OK") {
        setState(() {
          _suggestions = data["predictions"];
        });
      } else {
        debugPrint("Autocomplete error: ${data['status']}");
      }
    } catch (e) {
      debugPrint("Error fetching autocomplete: $e");
    }
  }

  /// 📌 Place details
  Future<void> selectPlace(String placeId, String name) async {
    _suggestions.clear();

    try {
      final url = Uri.parse(
        "https://maps.googleapis.com/maps/api/place/details/json"
        "?place_id=$placeId"
        "&key=$apiKey",
      );

      final res = await http.get(url);
      final data = json.decode(res.body);

      if (data["status"] != "OK") return;

      final loc = data["result"]["geometry"]["location"];
      final LatLng dest = LatLng(loc["lat"], loc["lng"]);

      if (!mounted) return;

      // Remove existing marker with same id first
      _markers.removeWhere((m) => m.markerId.value == placeId);

      // Add marker safely
      _markers.add(
        Marker(
          markerId: MarkerId(placeId),
          position: dest,
          infoWindow: InfoWindow(title: name),
        ),
      );

      final controller = await _controller.future;
      // Animate camera only if controller is ready
      if (controller != null) {
        controller.animateCamera(CameraUpdate.newLatLngZoom(dest, 16));
      }

      setState(() {});
    } catch (e) {
      debugPrint("Error selecting place: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Bahawalpur Search Map")),
      body: Column(
        children: [
          /// 🔍 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              onChanged: searchPlaces,
              decoration: InputDecoration(
                hintText: "Search places in Bahawalpur...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          /// 📋 SUGGESTIONS
          if (_suggestions.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final s = _suggestions[index];
                  return ListTile(
                    title: Text(s["description"]),
                    onTap: () {
                      selectPlace(s["place_id"], s["description"]);
                    },
                  );
                },
              ),
            ),

          /// 🗺 MAP
          Expanded(
            flex: 2,
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: bwpLocation,
                zoom: 14,
              ),
              markers: _markers,
              myLocationEnabled: true,
              onMapCreated: (GoogleMapController controller) {
                if (!_controller.isCompleted) {
                  _controller.complete(controller);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
