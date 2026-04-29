import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/vital_sign.dart';

class ReportService {
  // API key should be loaded from environment variables or secure storage
  // For development, set GROQ_API_KEY environment variable
  static String get _apiKey => const String.fromEnvironment('GROQ_API_KEY', defaultValue: '');
  static const String _apiUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static Future<String> generateReport(List<VitalSign> history) async {
    final avgHR = history.map((v) => v.heartRate).reduce((a, b) => a + b) / history.length;
    final avgO2 = history.map((v) => v.oxygenLevel).reduce((a, b) => a + b) / history.length;
    final avgTemp = history.map((v) => v.temperature).reduce((a, b) => a + b) / history.length;

    final prompt = '''
Eres un asistente médico. Analiza estos signos vitales promedio de un paciente y genera un reporte corto en español:

- Frecuencia cardíaca promedio: ${avgHR.toStringAsFixed(1)} bpm (normal: 60-100)
- Saturación de oxígeno promedio: ${avgO2.toStringAsFixed(1)}% (normal: 95-100)
- Temperatura promedio: ${avgTemp.toStringAsFixed(1)}°C (normal: 36.1-37.5)

Indica si cada signo está en rango normal o no, y da una conclusión general breve.
''';

    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': 'llama-3.3-70b-versatile',
        'messages': [
          {
            'role': 'system',
            'content': 'Eres un asistente médico que genera reportes de signos vitales en español.'
          },
          {
            'role': 'user',
            'content': prompt
          }
        ],
        'max_tokens': 500,
        'temperature': 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    } else {
      final error = jsonDecode(response.body);
      throw Exception('Error ${response.statusCode}: ${error['error']['message']}');
    }
  }
}