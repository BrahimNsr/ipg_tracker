import 'package:flutter/material.dart';

class FloatingSearchBar extends StatelessWidget {
  final VoidCallback onManualLookup;
  final Function(String) onSearch;

  const FloatingSearchBar({
    super.key,
    required this.onManualLookup,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {},
          ),
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search family members...',
                border: InputBorder.none,
              ),
              onSubmitted: onSearch,
            ),
          ),
          Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.blue[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.blue),
              onPressed: onManualLookup,
              tooltip: 'Manual IP/GPS Lookup',
            ),
          ),
        ],
      ),
    );
  }
}