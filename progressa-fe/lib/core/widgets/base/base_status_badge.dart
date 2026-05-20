import 'package:flutter/material.dart';

class BaseStatusBadge extends StatelessWidget {
  final String status;
  final String? type; // 'attendance', 'grade', etc.

  const BaseStatusBadge({super.key, required this.status, this.type});

  Color _getColor(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'present':
      case 'active':
      case 'approved':
        return Colors.green;
      case 'absent':
      case 'inactive':
      case 'rejected':
      case 'failed':
        return Theme.of(context).colorScheme.error;
      case 'late':
      case 'pending':
      case 'warning':
        return Colors.orange;
      case 'excused':
      case 'justified':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getLocalizedLabel(String status) {
    final Map<String, String> statusLabels = {
      'absent': 'Absent',
      'present': 'Présent',
      'late': 'En retard',
      'excused': 'Excusé',
      'active': 'Actif',
      'inactive': 'Inactif',
      'rejected': 'Rejeté',
      'failed': 'Échoué',
      'pending': 'En attente',
      'warning': 'Avertissement',
      'justified': 'Justifié',
    };
    return statusLabels[status.toLowerCase()] ?? status;
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor(context, status);
    final label = _getLocalizedLabel(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
