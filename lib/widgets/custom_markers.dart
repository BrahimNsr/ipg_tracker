import 'package:flutter/material.dart';

class UserLocationMarker extends StatelessWidget {
  final bool isGps;

  const UserLocationMarker({super.key, required this.isGps});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isGps ? Colors.blue : Colors.orange,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: (isGps ? Colors.blue : Colors.orange).withOpacity(0.4),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(Icons.person, color: Colors.white, size: 24),
    );
  }
}

class ManualLookupMarker extends StatelessWidget {
  const ManualLookupMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.purple,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            'MANUAL LOOKUP',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Icon(
          Icons.location_pin,
          color: Colors.purple,
          size: 40,
        ),
      ],
    );
  }
}