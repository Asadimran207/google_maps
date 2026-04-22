import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GoogleMapTheme extends StatefulWidget {
  @override
  State<GoogleMapTheme> createState() => _GoogleMapThemeState();
}

class _GoogleMapThemeState extends State<GoogleMapTheme> {
  static const _initialposition = CameraPosition(
    target: LatLng(29.391331171730716, 71.66591266906298),
    zoom: 14,
  );

  final Completer<GoogleMapController> _controller = Completer();

  String themeformap = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    DefaultAssetBundle.of(context).loadString('i_theme/Dark_theme.json').then((
      value,
    ) {
      themeformap = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Theme style google map"),
        centerTitle: true,
        backgroundColor: Colors.cyan,
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: () {
                  _controller.future.then((value) {
                    DefaultAssetBundle.of(
                      context,
                    ).loadString('i_theme/Dark_theme.json').then((style) {
                      value.setMapStyle(style);
                    });
                  });
                },
                child: const Text("Dark"),
              ),
              PopupMenuItem(
                onTap: () {
                  _controller.future.then((value) {
                    DefaultAssetBundle.of(
                      context,
                    ).loadString('i_theme/Retro_theme.json').then((style) {
                      value.setMapStyle(style);
                    });
                  });
                },
                child: const Text("Retro"),
              ),
              PopupMenuItem(
                onTap: () {
                  _controller.future.then((value) {
                    DefaultAssetBundle.of(
                      context,
                    ).loadString('i_theme/Silver_theme.json').then((style) {
                      value.setMapStyle(style);
                    });
                  });
                },
                child: const Text("Silver"),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: GoogleMap(
          initialCameraPosition: _initialposition,

          // mapType: MapType.satellite,
          mapType: MapType.normal,
          onMapCreated: (GoogleMapController controller) {
            _controller.complete(controller);
            controller.setMapStyle(themeformap);
          },
        ),
      ),
    );
  }
}
