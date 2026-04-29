import 'dart:async';
import '../models/vital_sign.dart';
import 'api_service.dart';

class VitalSignsService {
  final _controller = StreamController<VitalSign>.broadcast();
  Stream<VitalSign> get stream => _controller.stream;

  Timer? _timer;

  void startMonitoring() {
    _timer = Timer.periodic(const Duration(seconds: 2), (_) async {
      try {
        final vital = await ApiService.fetchVitalSigns();
        _controller.add(vital);
      } catch (e) {
        _controller.addError(e);
      }
    });
  }

  void stopMonitoring() => _timer?.cancel();

  void dispose() {
    stopMonitoring();
    _controller.close();
  }
}