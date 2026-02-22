import 'package:flutter/material.dart';
import '../models/location_model.dart';
import '../services/ip_location_service.dart';

class ManualLookupScreen extends StatefulWidget {
  final Function(LocationModel) onResult;

  const ManualLookupScreen({super.key, required this.onResult});

  @override
  State<ManualLookupScreen> createState() => _ManualLookupScreenState();
}

class _ManualLookupScreenState extends State<ManualLookupScreen> {
  final _controller = TextEditingController();
  final _ipService = IpLocationService();
  bool _isLoading = false;
  String? _error;

  Future<void> _performLookup() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final input = _controller.text.trim();
    Map<String, dynamic>? result;
    LocationSource source = LocationSource.manual;

    try {
      // 1. الفحص إذا كان المدخل IP
      if (_ipService.isValidIp(input)) {
        result = await _ipService.getLocationFromSpecificIp(input);
        source = LocationSource.ip;
      } 
      // 2. الفحص إذا كان المدخل إحداثيات (lat, lng)
      else {
        final coords = _ipService.parseCoordinates(input);
        if (coords != null) {
          result = {
            'lat': coords['lat'],
            'lon': coords['lng'],
            'city': 'Manual Coordinates',
            'regionName': '',
            'query': input,
          };
          source = LocationSource.manual;
        }
      }

      // 3. معالجة النتيجة النهائية
      if (result != null) {
        final location = LocationModel(
          userId: 'manual_lookup_${DateTime.now().millisecondsSinceEpoch}',
          latitude: (result['lat'] as num).toDouble(),
          longitude: (result['lon'] as num).toDouble(),
          source: source,
          timestamp: DateTime.now(),
          address: "${result['city']}${result['regionName']?.isNotEmpty == true ? ', ${result['regionName']}' : ''}",
          accuracy: 0.0,
          isOnline: true,
        );

        widget.onResult(location);
        if (mounted) Navigator.pop(context);
      } else {
        setState(() => _error = 'Could not find location for this input');
      }
    } catch (e) {
      setState(() => _error = 'Error: ${e.toString()}');
      print('Error during manual lookup: $e'); 
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Manual Location Lookup',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter an IP address or GPS coordinates (lat, lng)',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'e.g., 8.8.8.8 or 40.7128, -74.0060',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              errorText: _error,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _performLookup,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('LOOKUP LOCATION', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Examples:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[900])),
                const SizedBox(height: 4),
                Text('• IP: 1.1.1.1', style: TextStyle(color: Colors.blue[800])),
                Text('• Coords: 51.5074, -0.1278', style: TextStyle(color: Colors.blue[800])),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}