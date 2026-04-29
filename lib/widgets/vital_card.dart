import 'package:flutter/material.dart';

class VitalCard extends StatelessWidget {
  final IconData icon;
  final String label, value, unit, normalRange;
  final bool isCritical;
  final Color color;

  const VitalCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.isCritical,
    required this.color,
    required this.normalRange,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isCritical
              ? Colors.red.withOpacity(0.2)
              : const Color(0xFF1D1E33),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCritical ? Colors.redAccent : color.withOpacity(0.5),
            width: isCritical ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: isCritical ? Colors.redAccent : color, size: 24),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: isCritical ? Colors.redAccent : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
            Text(unit,
                style: TextStyle(
                    color: isCritical ? Colors.redAccent : color,
                    fontSize: 11)),
            const SizedBox(height: 2),
            Text(label,
                style:
                    const TextStyle(color: Colors.white54, fontSize: 10),
                textAlign: TextAlign.center),
            Text(normalRange,
                style:
                    const TextStyle(color: Colors.white24, fontSize: 9),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}