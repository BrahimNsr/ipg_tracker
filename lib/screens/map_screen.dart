import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';
import '../services/auth_service.dart';
import '../widgets/floating_search_bar.dart';
import '../widgets/draggable_bottom_sheet.dart';
import '../widgets/custom_markers.dart';
import 'manual_lookup_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final List<Marker> _markers = [];
  LocationModel? _manualLookupResult;

  @override
  void initState() {
    super.initState();
    _initializeTracking();
  }

  Future<void> _initializeTracking() async {
    final authService = context.read<AuthService>();
    final locationService = context.read<LocationService>();

    if (authService.currentUser != null) {
      await locationService.initializeTracking(authService.currentUser!.uid);
    }
  }

  void _onManualLookupResult(LocationModel location) {
    setState(() {
      _manualLookupResult = location;
      _markers.add(
        Marker(
          point: LatLng(location.latitude, location.longitude),
          width: 80,
          height: 80,
          child: const ManualLookupMarker(),
        ),
      );
    });

    _mapController.move(
      LatLng(location.latitude, location.longitude),
      15,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Consumer<LocationService>(
            builder: (context, locationService, _) {
              final currentLoc = locationService.currentLocation;

              return FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: currentLoc != null
                      ? LatLng(currentLoc.latitude, currentLoc.longitude)
                      : const LatLng(0, 0),
                  initialZoom: 13,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=YOUR_MAPTILER_KEY',
                    userAgentPackageName: 'com.ipgtracker.app',
                  ),

                  MarkerLayer(
                    markers: [
                      if (currentLoc != null)
                        Marker(
                          point: LatLng(currentLoc.latitude, currentLoc.longitude),
                          width: 60,
                          height: 60,
                          child: UserLocationMarker(
                            isGps: currentLoc.source == LocationSource.gps,
                          ),
                        ),
                      if (_manualLookupResult != null)
                        Marker(
                          point: LatLng(
                            _manualLookupResult!.latitude,
                            _manualLookupResult!.longitude,
                          ),
                          width: 80,
                          height: 80,
                          child: const ManualLookupMarker(),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: FloatingSearchBar(
              onManualLookup: () => _showManualLookupSheet(context),
              onSearch: (query) {},
            ),
          ),

          const DraggableFamilySheet(),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showKillSwitchDialog(context),
        backgroundColor: Colors.red,
        icon: const Icon(Icons.location_off),
        label: const Text('STOP SHARING'),
      ),
    );
  }

  void _showManualLookupSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ManualLookupScreen(
        onResult: _onManualLookupResult,
      ),
    );
  }

  void _showKillSwitchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Location Sharing?'),
        content: const Text(
          'This will immediately stop sharing your location with all family members. You can restart sharing anytime.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<LocationService>().stopTracking();
              await context.read<AuthService>().signOut();
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('STOP SHARING'),
          ),
        ],
      ),
    );
  }
}