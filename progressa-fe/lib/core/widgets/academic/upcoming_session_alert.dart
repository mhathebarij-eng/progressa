import 'package:flutter/material.dart';

import 'package:progressa/data/models/timetable_model.dart';
import 'package:progressa/pages/timetable/timetable_view_page.dart';

class UpcomingSessionAlert extends StatelessWidget {
  final TimetableModel session;

  const UpcomingSessionAlert({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final subjectName = session.subjectName is Map
        ? (session.subjectName['fr'] ??
              session.subjectName.values.firstOrNull ??
              '')
        : session.subjectName.toString();

    final roomName = session.room is Map
        ? (session.room!['fr'] ?? session.room!.values.firstOrNull ?? '')
        : session.room.toString();

    final roomDisplay = roomName.isNotEmpty ? roomName : 'Salle à confirmer';

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TimetableViewPage()),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(
              context,
            ).colorScheme.secondary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.timer_outlined,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'À VENIR',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    subjectName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Commence à ${session.startTime.substring(0, 5)} • $roomDisplay',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.secondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
