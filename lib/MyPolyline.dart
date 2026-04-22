import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MyPolyline extends StatefulWidget {
  @override
  State<MyPolyline> createState() => _MyPolylineState();
}

class _MyPolylineState extends State<MyPolyline> {
  static const _initialposition = CameraPosition(
    target: LatLng(29.39204634481307, 71.6631867206266),
    zoom: 14,
  );

  final Completer<GoogleMapController> _controller = Completer();
  final Set<Marker> MyMarker = {};

  final Set<Polyline> _mypolyline = {};
  List<LatLng> mypoints = [
    LatLng(29.38031199228763, 71.7565551238149),
    LatLng(29.377168569885963, 71.72628876850109),
    LatLng(29.38018689258021, 71.72048328336216),
    LatLng(29.388603713867717, 71.70179840314597),
    LatLng(29.392174276226925, 71.69365121000727),
    LatLng(29.398355400192646, 71.69079001560294),
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    for (int a = 0; a < mypoints.length; a++) {
      MyMarker.add(
        Marker(
          markerId: MarkerId(a.toString()),
          position: mypoints[a],
          infoWindow: const InfoWindow(
            title: "Adventure place",
            snippet: "10 out of 10 star",
          ),
          icon: BitmapDescriptor.defaultMarker,
        ),
      );
      setState(() {});
      _mypolyline.add(
        Polyline(
          polylineId: const PolylineId("First"),
          points: mypoints,
          color: Colors.cyan,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Polyline"), backgroundColor: Colors.cyan),
      body: SafeArea(
        child: GoogleMap(
          initialCameraPosition: _initialposition,
          // mapType: MapType.satellite,
          mapType: MapType.normal,
          markers: MyMarker,
          polylines: _mypolyline,
          onMapCreated: (GoogleMapController controller) {
            _controller.complete(controller);
          },
        ),
      ),
    );
  }
}
