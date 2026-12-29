import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();

  // Approximate FCSIT UNIMAS coordinates
  static const LatLng _fcsitLocation = LatLng(1.46369, 110.43005);

  LatLng? _userLocation;
  String _nearestHotel = '';
  double? _nearestDistance;
  bool _isLocating = false;

  Future<void> _locateMe(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> hotels,
  ) async {
    if (_isLocating) return;

    setState(() {
      _isLocating = true;
    });

    try {
      // Check location service
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage('Please enable your location service.');
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage('Location permission denied.');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Location permission permanently denied. '
          'Please enable it in app settings.',
        );

        await Geolocator.openAppSettings();
        return;
      }

      // Get current GPS location
      final position = await Geolocator.getCurrentPosition();

      if (!mounted) return;

      final currentLocation = LatLng(position.latitude, position.longitude);

      const Distance distance = Distance();

      String closestName = '';
      double closestDistance = double.infinity;

      // Find nearest hotel
      for (final hotel in hotels) {
        final data = hotel.data();

        final latitude = (data['latitude'] as num?)?.toDouble();

        final longitude = (data['longitude'] as num?)?.toDouble();

        if (latitude == null || longitude == null) {
          continue;
        }

        final hotelLocation = LatLng(latitude, longitude);

        final km = distance.as(
          LengthUnit.Kilometer,
          currentLocation,
          hotelLocation,
        );

        if (km < closestDistance) {
          closestDistance = km;
          closestName = data['name']?.toString() ?? 'Hotel';
        }
      }

      setState(() {
        _userLocation = currentLocation;
        _nearestHotel = closestName;
        _nearestDistance = closestDistance.isFinite ? closestDistance : null;
      });

      // Move map to user location
      _mapController.move(currentLocation, 14);

      if (closestName.isNotEmpty) {
        _showMessage(
          'Nearest hotel: $closestName '
          '(${closestDistance.toStringAsFixed(2)} km)',
        );
      } else {
        _showMessage('No hotel coordinates found in Firestore.');
      }
    } catch (e) {
      _showMessage('Unable to get your location: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Map'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Return to FCSIT',
            icon: const Icon(Icons.school),
            onPressed: () {
              _mapController.move(_fcsitLocation, 15);
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('hotels').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load hotel locations.'));
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final hotels = snapshot.data?.docs ?? [];

          final markers = <Marker>[
            // FCSIT marker
            Marker(
              point: _fcsitLocation,
              width: 130,
              height: 65,
              child: const Tooltip(
                message: 'FCSIT, UNIMAS',
                child: Column(
                  children: [
                    Icon(Icons.school, color: Colors.blue, size: 35),
                    Text(
                      'FCSIT',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Hotel markers from Firestore
            ...hotels.map((hotel) {
              final data = hotel.data();

              final latitude = (data['latitude'] as num?)?.toDouble();

              final longitude = (data['longitude'] as num?)?.toDouble();

              if (latitude == null || longitude == null) {
                return null;
              }

              final hotelName = data['name']?.toString() ?? 'Hotel';

              return Marker(
                point: LatLng(latitude, longitude),
                width: 120,
                height: 65,
                child: Tooltip(
                  message: hotelName,
                  child: Column(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 38,
                      ),
                      Text(
                        hotelName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).whereType<Marker>(),

            // User location marker
            if (_userLocation != null)
              Marker(
                point: _userLocation!,
                width: 45,
                height: 45,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                  size: 35,
                ),
              ),
          ];

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _fcsitLocation,
                  initialZoom: 11,
                  minZoom: 3,
                  maxZoom: 18,
                ),
                children: [
                  // OpenStreetMap tiles
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.hotel_reservation_app',
                    maxZoom: 19,
                  ),

                  // Map markers
                  MarkerLayer(markers: markers),

                  // OpenStreetMap attribution
                  SimpleAttributionLayer(
                    builder: (context) {
                      return const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          '© OpenStreetMap contributors',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.black,
                            backgroundColor: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

              // Locate Me button
              Positioned(
                right: 16,
                bottom: 24,
                child: FloatingActionButton.extended(
                  heroTag: 'locateMeButton',
                  onPressed: _isLocating ? null : () => _locateMe(hotels),
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.my_location),
                  label: Text(_isLocating ? 'Locating...' : 'Locate Me'),
                ),
              ),

              // Nearest hotel information
              if (_nearestHotel.isNotEmpty)
                Positioned(
                  left: 12,
                  right: 12,
                  top: 12,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Nearest Hotel: $_nearestHotel'
                        '${_nearestDistance == null ? '' : '\nDistance: ${_nearestDistance!.toStringAsFixed(2)} km'}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
