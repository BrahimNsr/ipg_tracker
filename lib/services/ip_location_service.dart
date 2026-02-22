import 'dart:convert';
import 'package:http/http.dart' as http;

class IpLocationService {
  static const String _baseUrl = 'http://ip-api.com/json';

  Future<Map<String, dynamic>?> getLocationFromIp() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/'), // أصلحت علامة $ هنا أيضاً
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getLocationFromSpecificIp(String ipAddress) async {
    try {
      // التعديل المهم هنا: حذفنا الشرطة لكي يتوافق مع اسم الدالة الجديد
      if (!isValidIp(ipAddress)) { 
        throw FormatException('Invalid IP address format');
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/$ipAddress'), // أصلحت علامة $ هنا أيضاً
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          return data;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // الدالة أصبحت عامة الآن وبدون شرطة
  bool isValidIp(String ip) { 
    final ipv4Regex = RegExp(
      r'^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$',
    );
    return ipv4Regex.hasMatch(ip);
  }

  Map<String, double>? parseCoordinates(String input) {
    try {
      final parts = input.split(',').map((s) => s.trim()).toList();
      if (parts.length == 2) {
        final lat = double.parse(parts[0]);
        final lng = double.parse(parts[1]);

        if (lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180) {
          return {'lat': lat, 'lng': lng};
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}