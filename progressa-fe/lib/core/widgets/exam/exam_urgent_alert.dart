import 'package:flutter/material.dart';

import 'package:progressa/data/models/exam_model.dart';
import 'package:progressa/pages/exam/exam_class_list_page.dart';

class ExamUrgentAlert extends StatelessWidget {
  final ExamModel exam;

  const ExamUrgentAlert({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    final examDate = DateTime.parse(exam.date);
    final isToday = DateTime.now().day == examDate.day;

    final examTitle = exam.title is Map
        ? (exam.title['fr'] ?? exam.title.values.firstOrNull ?? '')
        : exam.title.toString();

    final roomName = exam.room is Map
        ? (exam.room!['fr'] ?? exam.room!.values.firstOrNull ?? '')
        : exam.room.toString();

    final roomDisplay = roomName.isNotEmpty ? roomName : 'Salle à confirmer';

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ExamClassListPage()),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isToday ? 'EXAMEN AUJOURD\'HUI' : 'EXAMEN DEMAIN',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    examTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '${exam.startTime.substring(0, 5)} en $roomDisplay',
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
              color: Theme.of(context).primaryColor,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
