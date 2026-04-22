// // ignore_for_file: prefer_const_constructors, avoid_print, non_constant_identifier_names

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:google_maps/SearchPlaces.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'package:uuid/uuid.dart';

// class Locationsend extends StatefulWidget {
//   const Locationsend({super.key});

//   @override
//   State<Locationsend> createState() => _LocationsendState();
// }

// class _LocationsendState extends State<Locationsend> {
//   List<dynamic> ListforPlaces = [];
//   String tokenForSession = "1234";
//   final TextEditingController controller = TextEditingController();
//   var uuid = Uuid();

//   void makesuggestion(String input) async {
//     String googlePlacesApikey = "AIzaSyCkEVy4bVoK0nNd8uNP1EWESW-dyXTbRZs";
//     String groundURL =
//         'https://maps.googleapis.com/maps/api/place/autocomplete/json';
//     String request =
//         '$groundURL?input=$input&key=$googlePlacesApikey&sessiontoken=$tokenForSession';

//     var responseResult = await http.get(Uri.parse(request));

//     var Resultdata = responseResult.body.toString();

//     print("Result data");
//     print(Resultdata);

//     if (responseResult.statusCode == 200) {
//       setState(() {
//         ListforPlaces = jsonDecode(
//           responseResult.body.toString(),
//         )['predictions'];
//       });
//     } else {
//       throw Exception("Showing data failed");
//     }
//   }

//   void onModify() {
//     // ignore: unnecessary_null_comparison
//     if (tokenForSession == null) {
//       setState(() {
//         tokenForSession = uuid.v4();
//       });
//     }
//     makesuggestion(controller.text);
//   }

//   @override
//   void initState() {
//     super.initState();
//     controller.addListener(() {
//       onModify();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.orange, Colors.teal],
//           begin: Alignment.centerLeft,
//           end: Alignment.centerRight,
//           stops: [0.0, 1.0],
//           tileMode: TileMode.clamp,
//         ),
//       ),
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         appBar: AppBar(
//           centerTitle: true,
//           title: const Text("Places Api Google Map Search"),
//           flexibleSpace: Container(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Colors.teal, Colors.orange],
//                 begin: Alignment.centerLeft,
//                 end: Alignment.centerRight,
//                 stops: [0.0, 1.0],
//                 tileMode: TileMode.clamp,
//               ),
//             ),
//           ),
//         ),
//         body: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           child: Column(
//             children: [
//               TextFormField(
//                 controller: controller,
//                 decoration: InputDecoration(hintText: 'Search here'),
//               ),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: ListforPlaces.length,
//                   itemBuilder: ((context, index) {
//                     return ListTile(
//                       onTap: () async {
//                         List<Location> locations = await locationFromAddress(
//                           ListforPlaces[index]['description'],
//                         );

//                         LatLng selectedLatLng = LatLng(
//                           locations.last.latitude,
//                           locations.last.longitude,
//                         );
//                         print("bjkkhkhk");
//                         // ignore: use_build_context_synchronously
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) =>
//                                 SearchPlaces(selectedLocation: selectedLatLng),
//                           ),
//                         );
//                       },
//                       title: Text(ListforPlaces[index]['description']),
//                     );
//                   }),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
