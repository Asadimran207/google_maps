import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MyPolygone extends StatefulWidget {
  @override
  State<MyPolygone> createState() => _MyPolygoneState();
}

class _MyPolygoneState extends State<MyPolygone> {
  static const _initialposition = CameraPosition(
    target: LatLng(29.39204634481307, 71.6631867206266),
    zoom: 14,
  );

  final Completer<GoogleMapController> _controller = Completer();

  final Set<Polygon> _mypolygone = HashSet<Polygon>();

  List<LatLng> points = [
    const LatLng(29.380388202315146, 71.67023156367244),
    const LatLng(29.39084686669511, 71.68183110787706),
    const LatLng(29.392516637912635, 71.69408627862974),
    const LatLng(29.38517822836685, 71.67124021957225),
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _mypolygone.add(
      Polygon(
        polygonId: const PolygonId("first"),
        points: points,
        fillColor: Colors.cyan.withOpacity(0.3),
        geodesic: true,
        strokeWidth: 4,
        strokeColor: Colors.purple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Polygone"),
        centerTitle: true,
        backgroundColor: Colors.cyan,
      ),
      body: SafeArea(
        child: GoogleMap(
          initialCameraPosition: _initialposition,
          // mapType: MapType.satellite,
          mapType: MapType.normal,
          polygons: _mypolygone,
          // markers: Set<Marker>.of(MyMarker),
          onMapCreated: (GoogleMapController controller) {
            _controller.complete(controller);
          },
        ),
      ),
    );
  }
}
