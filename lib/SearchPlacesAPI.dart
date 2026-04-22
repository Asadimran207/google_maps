import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps/LOcation_ViewScreen.dart'; // path check kare
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class PlacesAPIGoogle extends StatefulWidget {
  @override
  State<PlacesAPIGoogle> createState() => _PlacesAPIGoogleState();
}

class _PlacesAPIGoogleState extends State<PlacesAPIGoogle> {
  final TextEditingController _controller = TextEditingController();
  GoogleMapController? mapController;

  List<dynamic> searchResults = [];
  Set<Marker> markers = {};

  LatLng? currentLatLng;
  var uuid = Uuid();
  String sessionToken = "12345";

  @override
  void initState() {
    super.initState();
    getCurrentLocation();
    _controller.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onSearchChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_controller.text.isEmpty) return;
    if (sessionToken.isEmpty) sessionToken = uuid.v4();
    searchPlaces(_controller.text);
  }

  Future<void> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("Location services are disabled.");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        print("Location permission denied");
        return;
      }
    }

    Position pos = await Geolocator.getCurrentPosition();
    setState(() {
      currentLatLng = LatLng(pos.latitude, pos.longitude);
      markers.add(
        Marker(
          markerId: MarkerId("current"),
          position: currentLatLng!,
          infoWindow: const InfoWindow(title: "My Location"),
        ),
      );
    });
  }

  Future<void> searchPlaces(String input) async {
    if (currentLatLng == null || input.isEmpty) return;

    try {
      String apiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
      String baseURL =
          "https://maps.googleapis.com/maps/api/place/textsearch/json";
      String request =
          "$baseURL?query=$input&location=${currentLatLng!.latitude},${currentLatLng!.longitude}&radius=5000&key=$apiKey";

      var response = await http.get(Uri.parse(request));
      if (response.statusCode != 200) return;

      var data = jsonDecode(response.body);
      if (data["results"] == null) return;

      searchResults = data["results"];
      markers.removeWhere((m) => m.markerId.value != "current");

      for (var place in searchResults) {
        double lat = place["geometry"]["location"]["lat"];
        double lng = place["geometry"]["location"]["lng"];

        double distance = Geolocator.distanceBetween(
          currentLatLng!.latitude,
          currentLatLng!.longitude,
          lat,
          lng,
        );

        markers.add(
          Marker(
            markerId: MarkerId(place["place_id"]),
            position: LatLng(lat, lng),
            infoWindow: InfoWindow(
              title: place["name"],
              snippet: "Distance: ${(distance / 1000).toStringAsFixed(2)} KM",
            ),
          ),
        );
      }

      setState(() {});
    } catch (e) {
      print("Error fetching places: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: currentLatLng == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  flex: 2,
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: currentLatLng!,
                      zoom: 14,
                    ),
                    markers: markers,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    onMapCreated: (controller) => mapController = controller,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextFormField(
                    controller: _controller,
                   // onChanged: ,
                    decoration: const InputDecoration(
                      hintText: "Search Places (e.g Hospital, Cafe, School)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      var place = searchResults[index];

                      double lat = place["geometry"]["location"]["lat"];
                      double lng = place["geometry"]["location"]["lng"];

                      double distance = Geolocator.distanceBetween(
                        currentLatLng!.latitude,
                        currentLatLng!.longitude,
                        lat,
                        lng,
                      ) / 1000;

                      return ListTile(
                        title: Text(place["name"]),
                        subtitle: Text(
                            "Distance: ${distance.toStringAsFixed(2)} KM"),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LocationViewScreen(
                                lat: lat,
                                lng: lng,
                                placeName: place["name"],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
