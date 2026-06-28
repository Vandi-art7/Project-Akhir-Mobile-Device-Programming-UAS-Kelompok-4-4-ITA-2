import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // Import utama
import 'package:geolocator/geolocator.dart';

class MapRouteScreen extends StatefulWidget {
  final Map<String, dynamic> order;
  const MapRouteScreen({Key? key, required this.order}) : super(key: key);

  @override
  State<MapRouteScreen> createState() => _MapRouteScreenState();
}

class _MapRouteScreenState extends State<MapRouteScreen> {
  late GoogleMapController mapController;
  LatLng? myLocation;
  LatLng destinationLocation = LatLng(-8.1645, 113.2132); // Default
  Set<Marker> markers = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initCoordinates();
  }

  void _initCoordinates() async {
    // Menyiapkan titik tujuan
    destinationLocation = LatLng(widget.order['lat'], widget.order['lng']);

    // Ambil lokasi saat ini
    Position position = await Geolocator.getCurrentPosition();

    setState(() {
      myLocation = LatLng(position.latitude, position.longitude);

      // Menambah marker
      markers.add(
        Marker(markerId: MarkerId('tujuan'), position: destinationLocation),
      );
      markers.add(Marker(markerId: MarkerId('kurir'), position: myLocation!));

      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: myLocation!,
                zoom: 14,
              ),
              markers: markers,
              onMapCreated: (controller) => mapController = controller,
            ),
    );
  }
}
