import 'package:progressa/core/utils/name_parser.dart';

class TimetableModel {
  final int id;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final dynamic className;
  final dynamic subjectName;
  final dynamic teacherName;
  final dynamic room;
  final int? classId;
  final int? subjectId;
  final int? teacherId;

  TimetableModel({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.className,
    required this.subjectName,
    required this.teacherName,
    this.room,
    this.classId,
    this.subjectId,
    this.teacherId,
  });

  factory TimetableModel.fromJson(Map<String, dynamic> json) {
    return TimetableModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      dayOfWeek: json['day_of_week']?.toString() ?? '',
      startTime: json['start_time'],
      endTime: json['end_time'],
      className: json['school_class']?['name'],
      subjectName: json['subject']?['name'],
      teacherName: NameParser.parse(json['teacher']),
      room: json['room'],
      classId: json['school_class_id'] ?? json['school_class']?['id'],
      subjectId: json['subject_id'] ?? json['subject']?['id'],
      teacherId: json['teacher_id'] ?? json['teacher']?['id'],
    );
  }
}
