import 'package:flutter/material.dart';

import 'package:progressa/data/models/timetable_model.dart';

class TimetableTimelineCard extends StatelessWidget {
  final TimetableModel item;
  final bool isFirst;
  final bool isLast;
  final int index;
  final bool isStudent;

  const TimetableTimelineCard({
    super.key,
    required this.item,
    required this.isFirst,
    required this.isLast,
    required this.index,
    required this.isStudent,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final cardColor = Theme.of(context).cardColor;
    final textTheme = Theme.of(context).textTheme;

    // Check if this session is currently happening
    final now = DateTime.now();
    final todayDay = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ][now.weekday - 1];
    final isToday = item.dayOfWeek.toLowerCase() == todayDay;

    bool isCurrentSession = false;

    if (isToday) {
      final startParts = item.startTime.split(':');
      final endParts = item.endTime.split(':');
      final startMinutes =
          int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
      final endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
      final nowMinutes = now.hour * 60 + now.minute;

      if (nowMinutes >= startMinutes && nowMinutes <= endMinutes) {
        isCurrentSession = true;
      }
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline column (Time Display)
          SizedBox(
            width: 50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.startTime.substring(0, 5),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: isCurrentSession
                        ? primaryColor
                        : textTheme.bodyLarge?.color,
                  ),
                ),
                Text(
                  item.endTime.substring(0, 5),
                  style: TextStyle(
                    color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Timeline indicator (Dot and Line)
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: isCurrentSession
                      ? primaryColor
                      : Theme.of(context).dividerColor.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                  border: isCurrentSession
                      ? Border.all(
                          color: primaryColor.withValues(alpha: 0.2),
                          width: 4,
                        )
                      : null,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.15),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Session Card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isCurrentSession
                      ? primaryColor.withValues(alpha: 0.3)
                      : Theme.of(context).dividerColor.withValues(alpha: 0.05),
                  width: 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // Active indicator strip
                  if (isCurrentSession)
                    Positioned.directional(
                      textDirection: Directionality.of(context),
                      start: 0,
                      top: 0,
                      bottom: 0,
                      width: 4,
                      child: Container(color: primaryColor),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.subjectName is Map
                              ? (item.subjectName['fr'] ??
                                    item.subjectName.values.firstOrNull ??
                                    '')
                              : item.subjectName.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Details row
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            // Teacher
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 14,
                                  color: textTheme.bodySmall?.color?.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  item.teacherName is Map
                                      ? (item.teacherName['fr'] ??
                                            item
                                                .teacherName
                                                .values
                                                .firstOrNull ??
                                            '')
                                      : item.teacherName.toString(),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textTheme.bodyMedium?.color,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            // Room
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.room_outlined,
                                  size: 14,
                                  color: textTheme.bodySmall?.color?.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Builder(
                                  builder: (context) {
                                    final roomText = item.room is Map
                                        ? (item.room!['fr'] ??
                                              item.room!.values.firstOrNull ??
                                              '')
                                        : item.room.toString();
                                    final displayRoom = roomText.isNotEmpty
                                        ? roomText
                                              .replaceAll('Salle ', 'Salle ')
                                              .replaceAll('salle ', 'Salle ')
                                        : 'À définir';
                                    return Text(
                                      displayRoom,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: textTheme.bodyMedium?.color,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            // Class (for Non-Students)
                            if (!isStudent)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.school_outlined,
                                    size: 14,
                                    color: textTheme.bodySmall?.color
                                        ?.withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    item.className is Map
                                        ? (item.className['fr'] ??
                                              item
                                                  .className
                                                  .values
                                                  .firstOrNull ??
                                              '')
                                        : item.className.toString(),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: textTheme.bodyMedium?.color,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
