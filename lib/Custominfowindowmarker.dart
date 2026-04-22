import 'dart:math';

import 'package:custom_info_window/custom_info_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Custominfowindowmarker extends StatefulWidget {
  @override
  State<Custominfowindowmarker> createState() => _CustominfowindowmarkerState();
}

class _CustominfowindowmarkerState extends State<Custominfowindowmarker> {
  final CustomInfoWindowController _custominfowindowcontroller =
      CustomInfoWindowController();
  final List<Marker> MyMarker = [];
  final List<LatLng> latlongformarkers = [
    const LatLng(29.40640364960939, 71.6803737906108),
    const LatLng(29.383052432346496, 71.6681270233844),
  ];

  onloaddata() {
    for (int a = 0; a < latlongformarkers.length; a++) {
      MyMarker.add(
        Marker(
          markerId: MarkerId(a.toString()),
          icon: BitmapDescriptor.defaultMarker,
          position: latlongformarkers[a],
          onTap: () {
            _custominfowindowcontroller.addInfoWindow!(
              Container(
                height: 300,
                width: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 90,
                        width: 300,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(
                              "https://www.supervettura.com/images/about/new-showroom/1.jpg",
                            ),
                            fit: BoxFit.fitWidth,
                            filterQuality: FilterQuality.high,
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(10.0)),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 10, right: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 100,
                              child: Text(
                                "Toyota Car",
                                maxLines: 2,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                              ),
                            ),
                            Spacer(),
                            Text("3 Min....."),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 10, right: 10, left: 10),
                        child: Text(
                          "Toyota cars showroom...buy one for good prices",
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              latlongformarkers[a],
            );
          },
        ),
      );
      setState(() {});
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    onloaddata();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(29.40640364960939, 71.6803737906108),
              zoom: 14,
            ),
            markers: Set<Marker>.of(MyMarker),
            onTap: (Position) {
              _custominfowindowcontroller.hideInfoWindow!();
            },
            onCameraMove: (Position) {
              _custominfowindowcontroller.onCameraMove!();
            },
            onMapCreated: (GoogleMapController controller) {
              _custominfowindowcontroller.googleMapController = controller;
            },
          ),
          CustomInfoWindow(
            controller: _custominfowindowcontroller,
            height: 150,
            width: 200,
            offset: 40,
          ),
        ],
      ),
    );
  }
}
