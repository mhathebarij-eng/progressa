import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/exam_model.dart';
import 'package:progressa/data/models/timetable_model.dart';
import 'package:progressa/data/providers/exam_provider.dart';
import 'package:progressa/data/providers/timetable_provider.dart';
import 'package:intl/intl.dart';

final upcomingSessionProvider = Provider<TimetableModel?>((ref) {
  final timetableAsync = ref.watch(timetableProvider);
  return timetableAsync.when(
    data: (sessions) {
      final now = DateTime.now();
      final currentDay = DateFormat('EEEE').format(now).toLowerCase();

      // Filter sessions for today
      final todaySessions = sessions
          .where((s) => s.dayOfWeek.toLowerCase() == currentDay)
          .toList();

      TimeOfDay parseTime(String time) {
        final parts = time.split(':');
        return TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }

      int timeToMinutes(TimeOfDay time) => time.hour * 60 + time.minute;
      final currentMinutes = now.hour * 60 + now.minute;

      // Find sessions starting in the future
      final upcoming = todaySessions.where((s) {
        final start = parseTime(s.startTime);
        final startMinutes = timeToMinutes(start);
        return startMinutes > currentMinutes;
      }).toList();

      if (upcoming.isEmpty) return null;

      // Sort by start time
      upcoming.sort((a, b) {
        final aStart = parseTime(a.startTime);
        final bStart = parseTime(b.startTime);
        return timeToMinutes(aStart).compareTo(timeToMinutes(bStart));
      });

      final next = upcoming.first;
      final nextStart = parseTime(next.startTime);
      final minutesUntil = timeToMinutes(nextStart) - currentMinutes;

      // Only show if within 60 minutes
      if (minutesUntil <= 60) {
        return next;
      }
      return null;
    },
    loading: () => null,
    error: (_, _) => null,
  );
});

final urgentExamsProvider = Provider<List<ExamModel>>((ref) {
  final examsAsync = ref.watch(examsProvider);
  return examsAsync.when(
    data: (exams) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));

      return exams.where((exam) {
        final examDate = DateTime.parse(exam.date);
        final dateOnly = DateTime(examDate.year, examDate.month, examDate.day);
        return dateOnly.isAtSameMomentAs(today) ||
            dateOnly.isAtSameMomentAs(tomorrow);
      }).toList();
    },
    loading: () => [],
    error: (_, _) => [],
  );
});

// Helper for TimeOfDay since it's not in basic dart:core
class TimeOfDay {
  final int hour;
  final int minute;
  TimeOfDay({required this.hour, required this.minute});
}
