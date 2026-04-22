import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:ui' as ui;

class CustomMarkers extends StatefulWidget {
  @override
  State<CustomMarkers> createState() => _CustomMarkersState();
}

class _CustomMarkersState extends State<CustomMarkers> {
  static const _initialposition = CameraPosition(
      target: LatLng(29.39204634481307, 71.6631867206266), zoom: 14);

  final Completer<GoogleMapController> _controller = Completer();
  final List<Marker> MyMarker = [];
  List<String> fileimages = [
    "images/bicycle.png",
    "images/sport-car.png",
  ];
  final List<LatLng> latlongforimages = [
    const LatLng(29.40640364960939, 71.6803737906108),
    const LatLng(29.383052432346496, 71.6681270233844),
  ];

  Future<Uint8List> getimagefrommarker(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetHeight: width);
    ui.FrameInfo frameInfo = await codec.getNextFrame();
    return (await frameInfo.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }

  packdata() async {
    for (int a = 0; a < fileimages.length; a++) {
      final Uint8List iconmarker = await getimagefrommarker(fileimages[a], 90);
      MyMarker.add(Marker(
        markerId: MarkerId(a.toString()),
        position: latlongforimages[a],
      icon: BitmapDescriptor.fromBytes(iconmarker),
      infoWindow: InfoWindow(title: "Title marker:$a")));
      setState(() {
        
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    packdata();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: GoogleMap(
              initialCameraPosition: _initialposition,
              // mapType: MapType.satellite,
              mapType: MapType.normal,
              markers: Set<Marker>.of(MyMarker),
              onMapCreated: (GoogleMapController controller) {
                _controller.complete(controller);
              })),
    );
  }
}