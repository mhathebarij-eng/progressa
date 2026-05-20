class HolidayModel {
  final String name;
  final DateTime date;
  final String? description;
  final String icon;

  HolidayModel({
    required this.name,
    required this.date,
    this.description,
    this.icon = '🎉',
  });

  bool get isToday {
    final now = DateTime.now();
    return now.year == date.year &&
        now.month == date.month &&
        now.day == date.day;
  }

  int get daysUntil {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final holidayDate = DateTime(date.year, date.month, date.day);
    return holidayDate.difference(today).inDays;
  }
}
