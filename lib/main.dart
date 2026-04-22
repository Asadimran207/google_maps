import 'package:flutter/material.dart';
import 'package:google_maps/MyMapScreen.dart';
import 'package:google_maps/PlacesAPIgoogle.dart';
import 'package:google_maps/SearchPlaces.dart';
import 'package:google_maps/SearchPlacesAPI.dart';
import 'package:google_maps/custominfowindowmarker.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: MyMapScreen(), // ✅ Your working screen
    );
  }
}

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home Screen")),
      body: Center(
        child: IconButton(
          iconSize: 80,
          icon: const Icon(Icons.location_on, color: Colors.red),
          onPressed: () {
            LatLng initialLocation = const LatLng(
              29.40640364960939,
              71.6803737906108,
            );

            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (context) =>
            //         MyMapScreen(initialLocation: initialLocation),
            //   ),
            // );
          },
        ),
      ),
    );
  }
}
