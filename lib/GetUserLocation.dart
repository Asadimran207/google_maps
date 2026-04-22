import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GetUserLocation extends StatefulWidget {
  @override
  State<GetUserLocation> createState() => _GetUserLocationState();
}

class _GetUserLocationState extends State<GetUserLocation> {
  static const _initialposition = CameraPosition(
      target: LatLng(29.39204634481307, 71.6631867206266), zoom: 14);
  final List<Marker> MyMarker = [];
  final List<Marker> markerList = const [
    Marker(
      markerId: MarkerId("First"),
      position: LatLng(29.397452479919092, 71.70008678738701),
      infoWindow: InfoWindow(title: "My Home"),
    ),
  ];
  final Completer<GoogleMapController> _controller = Completer();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    MyMarker.addAll(markerList);
    //PackData();
  }

  Future<Position> GetUserLocation() async {
    await Geolocator.requestPermission()
        .then((Value) {})
        .onError((error, stackTrace) {
      print("error$error");
    });
    return await Geolocator.getCurrentPosition();
  }

  PackData() {
    GetUserLocation().then((value) async {
      print('My Location');
      print('${value.latitude} ${value.longitude}');
      MyMarker.add(Marker(
          markerId: const MarkerId('Second'),
          position: LatLng(value.latitude, value.longitude),
          infoWindow: const InfoWindow(
            title: 'My Location',
          )));
      CameraPosition cameraPosition = CameraPosition(
          target: LatLng(value.latitude, value.longitude), zoom: 14);

      final GoogleMapController controller = await _controller.future;

      controller.animateCamera(CameraUpdate.newCameraPosition(cameraPosition));
      setState(() {});
    });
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          PackData();
        },
        child: const Icon(Icons.radio_button_off),
      ),
    );
  }
}