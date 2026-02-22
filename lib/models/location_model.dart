import 'package:cloud_firestore/cloud_firestore.dart';

enum LocationSource { gps, ip, manual }

class LocationModel {
  final String userId;
  final double latitude;
  final double longitude;
  final double accuracy;
  final LocationSource source;
  final DateTime timestamp;
  final String? address;
  final bool isOnline;

  LocationModel({
    required this.userId,
    required this.latitude,
    required this.longitude,
    this.accuracy = 0.0,
    required this.source,
    required this.timestamp,
    this.address,
    this.isOnline = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'source': source.name,
      'timestamp': Timestamp.fromDate(timestamp),
      'address': address,
      'isOnline': isOnline,
    };
  }

  factory LocationModel.fromMap(Map<String, dynamic> map) {
    return LocationModel(
      userId: map['userId'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      accuracy: (map['accuracy'] ?? 0.0).toDouble(),
      source: LocationSource.values.firstWhere(
        (e) => e.name == map['source'],
        orElse: () => LocationSource.gps,
      ),
      timestamp: map['timestamp'] != null ? (map['timestamp'] as Timestamp).toDate() : DateTime.now(),
      address: map['address'],
      isOnline: map['isOnline'] ?? true,
    );
  }

  LocationModel copyWith({
    String? userId,
    double? latitude,
    double? longitude,
    double? accuracy,
    LocationSource? source,
    DateTime? timestamp,
    String? address,
    bool? isOnline,
  }) {
    return LocationModel(
      userId: userId ?? this.userId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      source: source ?? this.source,
      timestamp: timestamp ?? this.timestamp,
      address: address ?? this.address,
      isOnline: isOnline ?? this.isOnline,
    );
  }
}