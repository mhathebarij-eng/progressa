import 'package:flutter/material.dart';

import 'package:progressa/data/models/grade_model.dart';
import 'package:progressa/core/widgets/grade/grade_score_badge.dart';

class GradeEntryTile extends StatelessWidget {
  final GradeModel grade;

  const GradeEntryTile({super.key, required this.grade});

  @override
  Widget build(BuildContext context) {
    final name = grade.studentName is Map
        ? (grade.studentName['fr'] ??
              grade.studentName.values.firstOrNull ??
              '')
        : grade.studentName.toString();

    final description = grade.description is Map
        ? (grade.description['fr'] ??
              grade.description.values.firstOrNull ??
              '')
        : grade.description.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.03),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: Theme.of(
                  context,
                ).primaryColor.withValues(alpha: 0.1),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              GradeScoreBadge(score: grade.score),
            ],
          ),
          if (description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10, left: 40),
              child: Text(
                description,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
