import 'dart:async';
import 'package:flutter/material.dart'; 
import 'package:geolocator/geolocator.dart' as geo; 
import 'package:background_locator_2/background_locator.dart';
import 'package:background_locator_2/settings/android_settings.dart';
import 'package:background_locator_2/settings/ios_settings.dart';
import 'package:background_locator_2/settings/locator_settings.dart' as bg_settings;
import 'package:background_locator_2/location_dto.dart'; 
import '../models/location_model.dart';
import 'firebase_service.dart';
import 'ip_location_service.dart';

class LocationService extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final IpLocationService _ipService = IpLocationService();

  StreamSubscription<geo.Position>? _positionStream; // تم تحديد النوع بدقة هنا
  LocationModel? _currentLocation;
  bool _isTracking = false;
  bool _useIpFallback = false;

  LocationModel? get currentLocation => _currentLocation;
  bool get isTracking => _isTracking;
  bool get useIpFallback => _useIpFallback;

  // إزالة const هنا لتجنب تضارب المكتبات
  final geo.LocationSettings _locationSettings = const geo.LocationSettings(
    accuracy: geo.LocationAccuracy.high,
    distanceFilter: 10,
  );

  Future<void> initializeTracking(String userId) async {
    await startForegroundTracking(userId);
    await startBackgroundTracking(userId);
  }

  Future<void> startForegroundTracking(String userId) async {
    _positionStream = geo.Geolocator.getPositionStream(
      locationSettings: _locationSettings,
    ).listen(
      (geo.Position position) => _handlePositionUpdate(position, userId),
      onError: (error) async {
        debugPrint('GPS Error: $error');
        await _switchToIpFallback(userId);
      },
    );
    _isTracking = true;
    notifyListeners();
  }

  Future<void> startBackgroundTracking(String userId) async {
    await BackgroundLocator.initialize();

    await BackgroundLocator.registerLocationUpdate(
      callback,
      initCallback: initCallback,
      disposeCallback: disposeCallback,
      autoStop: false,
      iosSettings: const IOSSettings( // الـ iOS ثابتة لا مشكلة
        accuracy: bg_settings.LocationAccuracy.NAVIGATION,
        distanceFilter: 10,
      ),
      androidSettings: AndroidSettings( // تم حذف const هنا كما اتفقنا
        accuracy: bg_settings.LocationAccuracy.NAVIGATION,
        interval: 30,
        distanceFilter: 10,
        androidNotificationSettings: AndroidNotificationSettings(
          notificationChannelName: 'Ipg-Tracker Location',
          notificationTitle: 'Location Tracking Active',
          notificationMsg: 'Sharing location with family',
          notificationBigMsg: 'Ipg-Tracker is running in background to keep your family updated.',
          notificationIconColor: Colors.blue,
          notificationTapCallback: notificationCallback,
        ),
      ),
    );
  }

  static void callback(LocationDto locationDto) async {
    final LocationModel location = LocationModel(
      userId: 'background_user',
      latitude: locationDto.latitude,
      longitude: locationDto.longitude,
      accuracy: locationDto.accuracy,
      source: LocationSource.gps,
      timestamp: DateTime.now(),
    );

    await FirebaseService().updateLocation(location);
  }

  static void initCallback(Map<dynamic, dynamic> params) async {}
  static void disposeCallback() {}
  static void notificationCallback() {}

  void _handlePositionUpdate(geo.Position position, String userId) {
    _currentLocation = LocationModel(
      userId: userId,
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      source: LocationSource.gps,
      timestamp: DateTime.now(),
    );

    _firebaseService.updateLocation(_currentLocation!);
    _useIpFallback = false;
    notifyListeners();
  }

  Future<void> _switchToIpFallback(String userId) async {
    if (_useIpFallback) return;

    _useIpFallback = true;
    notifyListeners();

    final ipData = await _ipService.getLocationFromIp();
    if (ipData != null) {
      final location = LocationModel(
        userId: userId,
        latitude: ipData['lat'],
        longitude: ipData['lon'],
        accuracy: 5000,
        source: LocationSource.ip,
        timestamp: DateTime.now(),
        // تم إصلاح النص هنا بحذف الـ \
        address: "${ipData['city']}, ${ipData['regionName']}",
      );

      _currentLocation = location;
      await _firebaseService.updateLocation(location);
      notifyListeners();
    }
  }

  Future<void> stopTracking() async {
    await _positionStream?.cancel();
    await BackgroundLocator.unRegisterLocationUpdate();
    _isTracking = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }
}