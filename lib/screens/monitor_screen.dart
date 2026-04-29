import 'dart:async';
import 'package:flutter/material.dart';
import '../models/vital_sign.dart';
import '../services/vital_singns_stream.dart';
import '../widgets/vital_card.dart';
import '../widgets/line_painter.dart';
import 'report_screens.dart';

class MonitorScreen extends StatefulWidget {
  const MonitorScreen({super.key});

  @override
  State<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends State<MonitorScreen> {
  final VitalSignsService _service = VitalSignsService();
  StreamSubscription<VitalSign>? _subscription;

  VitalSign? _latest;
  final List<VitalSign> _history = [];
  bool _isMonitoring = false;
  bool _isConnected = true;
  String _connectionStatus = 'Conectando...';

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _service.startMonitoring();
    setState(() {
      _isMonitoring = true;
      _connectionStatus = 'Conectado';
    });

    _subscription = _service.stream.listen(
      (vital) {
        setState(() {
          _latest = vital;
          _isConnected = true;
          _connectionStatus = 'Conectado';
          _history.add(vital);
          if (_history.length > 20) _history.removeAt(0);
        });
      },
      onError: (error) {
        setState(() {
          _isConnected = false;
          _connectionStatus = 'Sin conexión';
        });
      },
    );
  }

  void _toggleMonitoring() {
    if (_isMonitoring) {
      _subscription?.pause();
      _service.stopMonitoring();
      setState(() {
        _isMonitoring = false;
        _connectionStatus = 'Pausado';
      });
    } else {
      _service.startMonitoring();
      _subscription?.resume();
      setState(() {
        _isMonitoring = true;
        _connectionStatus = 'Conectado';
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _service.dispose();
    super.dispose();
  }

  Widget _buildChart(String title, Color color, List<double> values,
      double minY, double maxY) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1D1E33),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: values.length < 2
                ? const Center(
                    child: Text('Recopilando datos...',
                        style: TextStyle(color: Colors.white38)))
                : CustomPaint(
                    size: const Size(double.infinity, 100),
                    painter: LinePainter(
                      values: values,
                      color: color,
                      minY: minY,
                      maxY: maxY,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vital = _latest;
    final hrValues = _history.map((v) => v.heartRate).toList();
    final o2Values = _history.map((v) => v.oxygenLevel).toList();
    final tempValues = _history.map((v) => v.temperature).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E21),
        title: const Text('Monitor de Signos Vitales',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Row(
              children: [
                Icon(
                  _isConnected ? Icons.wifi : Icons.wifi_off,
                  color:
                      _isConnected ? Colors.greenAccent : Colors.redAccent,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(_connectionStatus,
                    style: TextStyle(
                        color: _isConnected
                            ? Colors.greenAccent
                            : Colors.redAccent,
                        fontSize: 12)),
              ],
            ),
          ),
          // Botón reporte
          IconButton(
            icon: const Icon(Icons.assignment, color: Colors.greenAccent),
            onPressed: _history.length < 3
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ReportScreen(history: List.from(_history)),
                      ),
                    );
                  },
          ),
          // Botón pause/play
          IconButton(
            icon: Icon(
              _isMonitoring ? Icons.pause_circle : Icons.play_circle,
              color: Colors.greenAccent,
              size: 28,
            ),
            onPressed: _toggleMonitoring,
          ),
        ],
      ),
      body: vital == null
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.greenAccent),
                  SizedBox(height: 16),
                  Text('Conectando con la API...',
                      style: TextStyle(color: Colors.white54)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Última actualización: ${vital.timestamp.hour.toString().padLeft(2, '0')}:${vital.timestamp.minute.toString().padLeft(2, '0')}:${vital.timestamp.second.toString().padLeft(2, '0')}',
                    style:
                        const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      VitalCard(
                        icon: Icons.favorite,
                        label: 'Frec. Cardíaca',
                        value: vital.heartRate.toStringAsFixed(0),
                        unit: 'bpm',
                        isCritical: vital.isHeartRateCritical,
                        color: Colors.redAccent,
                        normalRange: '60–100',
                      ),
                      const SizedBox(width: 8),
                      VitalCard(
                        icon: Icons.air,
                        label: 'SpO2',
                        value: vital.oxygenLevel.toStringAsFixed(1),
                        unit: '%',
                        isCritical: vital.isOxygenCritical,
                        color: Colors.blueAccent,
                        normalRange: '95–100',
                      ),
                      const SizedBox(width: 8),
                      VitalCard(
                        icon: Icons.thermostat,
                        label: 'Temperatura',
                        value: vital.temperature.toStringAsFixed(1),
                        unit: '°C',
                        isCritical: vital.isTempCritical,
                        color: Colors.orangeAccent,
                        normalRange: '36.1–37.5',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildChart('❤️ Frecuencia Cardíaca (bpm)',
                      Colors.redAccent, hrValues, 50, 120),
                  const SizedBox(height: 12),
                  _buildChart('💨 Saturación de Oxígeno (%)',
                      Colors.blueAccent, o2Values, 90, 102),
                  const SizedBox(height: 12),
                  _buildChart('🌡️ Temperatura (°C)',
                      Colors.orangeAccent, tempValues, 35, 39),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D1E33),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('📡 Info del Stream',
                            style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text('• Tipo: StreamController.broadcast()',
                            style: TextStyle(
                                color: Colors.white38, fontSize: 12)),
                        const Text('• Fuente: API REST (jsonplaceholder)',
                            style: TextStyle(
                                color: Colors.white38, fontSize: 12)),
                        const Text('• Intervalo: cada 2 segundos',
                            style: TextStyle(
                                color: Colors.white38, fontSize: 12)),
                        Text('• Registros capturados: ${_history.length}',
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}