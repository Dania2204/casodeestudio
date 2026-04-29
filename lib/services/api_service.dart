import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/vital_sign.dart';

class ApiService {
  static const String _baseUrl =
      'https://jsonplaceholder.typicode.com/todos/1';

  static Future<VitalSign> fetchVitalSigns() async {
    final response = await http.get(Uri.parse(_baseUrl));
    if (response.statusCode == 200) {
      final random = Random();
      return VitalSign(
        heartRate: 55 + random.nextDouble() * 55,
        oxygenLevel: 93 + random.nextDouble() * 8,
        temperature: 35.8 + random.nextDouble() * 2.5,
        timestamp: DateTime.now(),
      );
    } else {
      throw Exception('Error del servidor: ${response.statusCode}');
    }
  }
}