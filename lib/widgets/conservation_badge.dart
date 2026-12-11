import 'package:flutter/material.dart';

class ConservationBadge extends StatelessWidget {
  final String status;

  const ConservationBadge({super.key, required this.status});

  Color _statusColor() {
    switch (status) {
      case 'Kritis':
        return const Color(0xFFD32F2F);
      case 'Terancam Punah':
        return const Color(0xFFF57C00);
      case 'Rentan':
        return const Color(0xFFFBC02D);
      case 'Hampir Terancam':
        return const Color(0xFF7CB342);
      default:
        return const Color(0xFF388E3C);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color, width: 1.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield_outlined, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            'Status: $status',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}