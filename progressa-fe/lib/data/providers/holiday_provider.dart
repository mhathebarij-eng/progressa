import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/holiday_model.dart';

final holidayProvider = Provider<List<HolidayModel>>((ref) {
  final currentYear = DateTime.now().year;

  return [
    HolidayModel(
      name: "New Year's Day",
      date: DateTime(currentYear, 1, 1),
      icon: '🎆',
    ),
    HolidayModel(
      name: "Revolution & Youth Day",
      date: DateTime(currentYear, 1, 14),
      icon: '✌️',
    ),
    HolidayModel(
      name: "Independence Day",
      date: DateTime(currentYear, 3, 20),
      icon: '🇹🇳',
    ),
    HolidayModel(
      name: "Martyrs' Day",
      date: DateTime(currentYear, 4, 9),
      icon: '🕊️',
    ),
    HolidayModel(
      name: "Aid El Fitr",
      date: DateTime(currentYear, 3, 31), // 2026 estimate
      icon: '🌙',
    ),
    HolidayModel(
      name: "Labour Day",
      date: DateTime(currentYear, 5, 1),
      icon: '🛠️',
    ),
    HolidayModel(
      name: "Aid El Kebir",
      date: DateTime(currentYear, 6, 7), // 2026 estimate
      icon: '🐑',
    ),
    HolidayModel(
      name: "Republic Day",
      date: DateTime(currentYear, 7, 25),
      icon: '⚖️',
    ),
    HolidayModel(
      name: "Women's Day",
      date: DateTime(currentYear, 8, 13),
      icon: '🌸',
    ),
    HolidayModel(
      name: "Evacuation Day",
      date: DateTime(currentYear, 10, 15),
      icon: '🚢',
    ),
    // Mock holiday for testing (within 3 days if others are far)
    HolidayModel(
      name: "Demo School Break",
      date: DateTime.now().add(const Duration(days: 2)),
      icon: '📚',
      description: "A short break for all students.",
    ),
  ];
});

final nextHolidayProvider = Provider<HolidayModel?>((ref) {
  final holidays = ref.watch(holidayProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final upcomingHolidays = holidays
      .where((h) => !h.date.isBefore(today))
      .toList();
  upcomingHolidays.sort((a, b) => a.date.compareTo(b.date));

  return upcomingHolidays.isNotEmpty ? upcomingHolidays.first : null;
});
