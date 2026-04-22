// import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:http/http.dart' as http;
// import 'package:uuid/uuid.dart';

// class PlacesAPIGoogle extends StatefulWidget {
//   final String? chatId; // chatId must not be nullable now

//   PlacesAPIGoogle({Key? key, required this.chatId}) : super(key: key);

//   @override
//   State<PlacesAPIGoogle> createState() => _PlacesAPIGoogleState();
// }

// class _PlacesAPIGoogleState extends State<PlacesAPIGoogle> {
//   final TextEditingController _controller = TextEditingController();
//   List<dynamic> listforplaces = [];
//   String tokenforsession = '37465';
//   var uuid = Uuid();

//   void makeSuggestions(String input) async {
//     if (input.isEmpty) {
//       setState(() {
//         listforplaces = [];
//       });
//       return;
//     }

//     String googlemapapi = 'AIzaSyCkEVy4bVoK0nNd8uNP1EWESW-dyXTbRZs';
//     String groundurl =
//         'https://maps.googleapis.com/maps/api/place/autocomplete/json';
//     String request =
//         '$groundurl?input=$input&key=$googlemapapi&sessiontoken=$tokenforsession';

//     try {
//       var responseresult = await http.get(Uri.parse(request));
//       if (responseresult.statusCode == 200) {
//         var decodedResponse = jsonDecode(responseresult.body);

//         if (decodedResponse['predictions'] != null) {
//           setState(() {
//             listforplaces = decodedResponse['predictions'];
//           });
//         } else {
//           setState(() {
//             listforplaces = [];
//           });
//         }
//       } else {
//         print("API call failed with status: ${responseresult.statusCode}");
//         setState(() {
//           listforplaces = [];
//         });
//       }
//     } catch (e) {
//       print("Exception while fetching suggestions: $e");
//       setState(() {
//         listforplaces = [];
//       });
//     }
//   }

//   void onmodify() {
//     if (tokenforsession.isEmpty) {
//       tokenforsession = uuid.v4();
//     }
//     makeSuggestions(_controller.text);
//   }

//   @override
//   void initState() {
//     super.initState();
//     _controller.addListener(() {
//       onmodify();
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.orange, Colors.teal],
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               // Custom AppBar
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(16.0),
//                 child: const Text(
//                   'Google API Map Search',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 8,
//                 ),
//                 child: TextFormField(
//                   controller: _controller,
//                   decoration: InputDecoration(
//                     hintText: 'Search here',
//                     filled: true,
//                     fillColor: Colors.white,
//                     prefixIcon: Icon(Icons.search),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: listforplaces.length,
//                   itemBuilder: (context, index) {
//                     return ListTile(
//                       tileColor: Colors.white.withOpacity(0.9),
//                       title: Text(listforplaces[index]['description']),
//                       onTap: () async {
//                         // try {
//                         //   String address = listforplaces[index]['description'];
//                         //   List<Location> locations =
//                         //       await locationFromAddress(address);
//                         //   double lat = locations.last.latitude;
//                         //   double lng = locations.last.longitude;

//                         //   Map<String, dynamic> message = {
//                         //     "sendBy": StaticData.model!.userID,
//                         //     "message": address,
//                         //     "time": FieldValue.serverTimestamp(),
//                         //     "type": "map",
//                         //     "latitude": lat,
//                         //     "longitude": lng,
//                         //   };

//                         //   await FirebaseFirestore.instance
//                         //       .collection('Ayesha chatroom')
//                         //       .doc(widget.chatId)
//                         //       .collection('Ayesha chats')
//                         //       .add(message);

//                         //   ScaffoldMessenger.of(context).showSnackBar(
//                         //     const SnackBar(
//                         //         content: Text("Location Sent Successfully!")),
//                         //   );

//                         //   Navigator.pop(context);
//                         // }
//                         // catch (e) {
//                         //   print("Error getting location: $e");
//                         //   ScaffoldMessenger.of(context).showSnackBar(
//                         //     SnackBar(
//                         //         content: Text("Error fetching location: $e")),
//                         //   );
//                         // }
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
