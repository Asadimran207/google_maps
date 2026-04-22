import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:geocoding/geocoding.dart';

class TransformLatLng extends StatefulWidget {
  const TransformLatLng({super.key});

  @override
  State<TransformLatLng> createState() => _TransformLatLngState();
}

class _TransformLatLngState extends State<TransformLatLng> {
  String placeM = '';
  String addressOnScreen = '';
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange, Colors.teal],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          stops: [0.0, 1.0],
          tileMode: TileMode.clamp,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              placeM,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(addressOnScreen),
            GestureDetector(
              onTap: () async {
                try {
                  List<Location> location = await locationFromAddress(
                    "29.39204634481307, 71.6631867206266",
                  );

                  List<Placemark> placemarks = await placemarkFromCoordinates(
                    29.39204634481307,
                    71.6631867206266,
                  );
                  setState(() {
                    placeM =
                        '${placemarks.reversed.last.country} ${placemarks.reversed.last.locality}';
                    addressOnScreen =
                        '${location.last.longitude} ${location.last.latitude}';
                  });
                } catch (e) {
                  print("Error: $e");
                  setState(() {
                    placeM = "Failed to get location";
                    print(placeM);
                  });
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Container(
                    height: 60,
                    width: 90,
                    decoration: BoxDecoration(
                      color: Colors.teal,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(1),
                          spreadRadius: 3,
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        "Hit to convert",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
