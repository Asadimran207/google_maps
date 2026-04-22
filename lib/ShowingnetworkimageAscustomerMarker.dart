import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import "dart:ui" as ui;

class ShowingNetworkImageAsCustomMarker extends StatefulWidget {
  @override
  State<ShowingNetworkImageAsCustomMarker> createState() =>
      _ShowingNetworkImageAsCustomMarkerState();
}

class _ShowingNetworkImageAsCustomMarkerState
    extends State<ShowingNetworkImageAsCustomMarker> {
  static const _initialposition = CameraPosition(
      target: LatLng(29.391331171730716, 71.66591266906298), zoom: 14);

  final Completer<GoogleMapController> _controller = Completer();
  final Set<Marker> MyMarker = {};
  List<LatLng> mypoints = [
    LatLng(29.38031199228763, 71.7565551238149),
    LatLng(29.377168569885963, 71.72628876850109),
    LatLng(29.38018689258021, 71.72048328336216),
    LatLng(29.388603713867717, 71.70179840314597),
    LatLng(29.392174276226925, 71.69365121000727),
    LatLng(29.398355400192646, 71.69079001560294),
  ];

  Future<Uint8List?> forloadingnetworkimage(String path) async {
    final completer = Completer<ImageInfo>();
    var image = NetworkImage(path);
    image.resolve(ImageConfiguration()).addListener(
        ImageStreamListener(((info, _) => completer.complete(info))));
    final imageInfo = await completer.future;
    final ByteData =
        await imageInfo.image.toByteData(format: ui.ImageByteFormat.png);

    return ByteData!.buffer.asUint8List();
  }

  onloadData() async {
    for (int a = 0; a < mypoints.length; a++) {
      Uint8List? Image = await forloadingnetworkimage(
          'https://i.pinimg.com/236x/03/eb/d6/03ebd625cc0b9d636256ecc44c0ea324.jpg');
      final ui.Codec imagecodecmarker = await ui.instantiateImageCodec(
          Image!.buffer.asUint8List(),
          targetHeight: 110,
          targetWidth: 110);
      final ui.FrameInfo frameInfo = await imagecodecmarker.getNextFrame();
      final ByteData? byteData =
          await frameInfo.image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List ImageMarkerResize = byteData!.buffer.asUint8List();

      MyMarker.add(Marker(
          markerId: MarkerId(a.toString()),
          position: mypoints[a],
          icon: BitmapDescriptor.fromBytes(ImageMarkerResize),
          infoWindow: InfoWindow(title: "My Marker title $a")));
      setState(() {});
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    onloadData();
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