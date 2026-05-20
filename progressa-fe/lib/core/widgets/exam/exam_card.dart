import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:progressa/data/models/exam_model.dart';
import 'package:progressa/core/theme/app_theme.dart';

class ExamCard extends StatelessWidget {
  final ExamModel exam;

  const ExamCard({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(exam.date);
    final dayFormatted = DateFormat('dd').format(date);
    // Hardcoded French month format
    final monthShort = DateFormat('MMM', 'fr').format(date);

    final primaryColor = Theme.of(context).primaryColor;
    final isToday = DateUtils.isSameDay(date, DateTime.now());

    final examTypeLabel = _getExamTypeLabel(exam.type?.toString());

    final examTitle = exam.title is Map
        ? (exam.title['fr'] ?? exam.title.values.firstOrNull ?? '')
        : exam.title.toString();

    final roomName = exam.room is Map
        ? (exam.room!['fr'] ?? exam.room!.values.firstOrNull ?? '')
        : exam.room.toString();

    final roomDisplay = roomName.isNotEmpty ? roomName : 'Salle à confirmer';

    final classNameLabel = exam.className is Map
        ? (exam.className?['fr'] ?? exam.className?.values.firstOrNull ?? '')
        : exam.className.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isToday
              ? primaryColor.withValues(alpha: 0.3)
              : Theme.of(context).dividerColor.withValues(alpha: 0.05),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        examTypeLabel.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    if (isToday)
                      _buildStatusBadge('AUJOURD\'HUI', AppTheme.danger),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  examTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _buildIconInfo(
                      context,
                      Icons.calendar_today_rounded,
                      '$dayFormatted $monthShort',
                      primaryColor,
                    ),
                    _buildIconInfo(
                      context,
                      Icons.access_time_rounded,
                      '${exam.startTime.substring(0, 5)} - ${exam.endTime.substring(0, 5)}',
                    ),
                    _buildIconInfo(context, Icons.room_rounded, roomDisplay),
                    if (exam.className != null)
                      _buildIconInfo(
                        context,
                        Icons.school_rounded,
                        classNameLabel,
                      ),
                  ],
                ),
              ],
            ),
          ),
          // Accent Bar
          if (isToday)
            Positioned.directional(
              textDirection: Directionality.of(context),
              start: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: Container(color: primaryColor),
            ),
        ],
      ),
    );
  }

  String _getExamTypeLabel(String? type) {
    if (type == null || type.isEmpty) return 'Écrit';
    final lower = type.toLowerCase();

    if (lower.contains('controle')) return 'Contrôle';
    if (lower.contains('synthese')) return 'Synthèse';
    if (lower.contains('ecrit')) return 'Écrit';
    if (lower.contains('oral')) return 'Oral';
    if (lower.contains('pratique')) return 'Pratique';

    return 'Examen';
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildIconInfo(
    BuildContext context,
    IconData icon,
    String label, [
    Color? iconColor,
  ]) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color:
              iconColor ?? textTheme.bodySmall?.color?.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: textTheme.bodyMedium?.color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
