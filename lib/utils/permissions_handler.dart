import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionsHandler {
  static Future<bool> requestAllPermissions(BuildContext context) async {
    LocationPermission locationPermission = await Geolocator.checkPermission();

    if (locationPermission == LocationPermission.denied) {
      locationPermission = await Geolocator.requestPermission();
      if (locationPermission == LocationPermission.denied) {
        _showPermissionDeniedDialog(context, 'Location');
        return false;
      }
    }

    if (locationPermission == LocationPermission.deniedForever) {
      _showSettingsDialog(context, 'Location');
      return false;
    }

    if (await Permission.locationAlways.isDenied) {
      final status = await Permission.locationAlways.request();
      if (status.isDenied) {
        _showPermissionDeniedDialog(context, 'Background Location');
        return false;
      }
    }

    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    return true;
  }

  static void _showPermissionDeniedDialog(BuildContext context, String permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('\$permission Permission Required'),
        content: Text(
          'Ipg-Tracker needs \$permission permission to share your location with family members. '
          'This is a family safety app and cannot function without location access.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static void _showSettingsDialog(BuildContext context, String permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('\$permission Permission Denied'),
        content: Text(
          'Please enable \$permission permission in your device settings to use Ipg-Tracker.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              openAppSettings();
              Navigator.pop(context);
            },
            child: const Text('OPEN SETTINGS'),
          ),
        ],
      ),
    );
  }
}