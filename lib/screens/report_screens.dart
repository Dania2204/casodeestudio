import 'package:flutter/material.dart';
import '../models/vital_sign.dart';
import '../services/report_service.dart';

class ReportScreen extends StatefulWidget {
  final List<VitalSign> history;
  const ReportScreen({super.key, required this.history});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String? _report;
  bool _isLoading = false;
  String? _error;

  // ✅ Sin auto-llamado, el usuario presiona el botón
  @override
  void initState() {
    super.initState();
  }

  Future<void> _fetchReport() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final report = await ReportService.generateReport(widget.history);
      setState(() { _report = report; _isLoading = false; });
    } catch (e) {
      setState(() { _error = 'Error: $e'; _isLoading = false; });
    }
  }

  double _avg(List<double> values) =>
      values.reduce((a, b) => a + b) / values.length;

  @override
  Widget build(BuildContext context) {
    final avgHR = _avg(widget.history.map((v) => v.heartRate).toList());
    final avgO2 = _avg(widget.history.map((v) => v.oxygenLevel).toList());
    final avgTemp = _avg(widget.history.map((v) => v.temperature).toList());

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E21),
        title: const Text('Reporte Médico',
            style: TextStyle(color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Promedios
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1D1E33),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📊 Promedios registrados',
                      style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _statRow('❤️ Frec. Cardíaca', '${avgHR.toStringAsFixed(1)} bpm'),
                  _statRow('💨 SpO2', '${avgO2.toStringAsFixed(1)}%'),
                  _statRow('🌡️ Temperatura', '${avgTemp.toStringAsFixed(1)}°C'),
                  _statRow('📋 Muestras', '${widget.history.length}'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Título + botón generar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('🤖 Análisis de Groq AI',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('Generar',
                      style: TextStyle(fontSize: 13)),
                  onPressed: _isLoading ? null : _fetchReport,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Área del reporte
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D1E33),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Colors.greenAccent.withOpacity(0.3)),
                ),
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                                color: Colors.greenAccent),
                            SizedBox(height: 12),
                            Text('Analizando signos vitales...',
                                style: TextStyle(color: Colors.white54)),
                          ],
                        ),
                      )
                    : _error != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Colors.redAccent, size: 40),
                                const SizedBox(height: 12),
                                Text(_error!,
                                    style: const TextStyle(
                                        color: Colors.redAccent),
                                    textAlign: TextAlign.center),
                              ],
                            ),
                          )
                        : _report == null
                            ? const Center(
                                child: Text(
                                  'Presiona "Generar" para analizar\nlos signos vitales con IA',
                                  style: TextStyle(color: Colors.white38),
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : SingleChildScrollView(
                                child: Text(
                                  _report!,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      height: 1.6),
                                ),
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
        ],
      ),
    );
  }
}