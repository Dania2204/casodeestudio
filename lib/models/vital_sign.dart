class VitalSign {
  final double heartRate;      // bpm — normal: 60–100
  final double oxygenLevel;    // % — normal: 95–100
  final double temperature;    // °C — normal: 36.1–37.2
  final DateTime timestamp;

  VitalSign({
    required this.heartRate,
    required this.oxygenLevel,
    required this.temperature,
    required this.timestamp,
  });

  bool get isHeartRateCritical => heartRate < 60 || heartRate > 100;
  bool get isOxygenCritical => oxygenLevel < 95;
  bool get isTempCritical => temperature < 36.1 || temperature > 37.5;
  bool get hasCritical => isHeartRateCritical || isOxygenCritical || isTempCritical;
}