import 'package:progressa/core/utils/name_parser.dart';

class AttendanceModel {
  final int id;
  final int studentId;
  final dynamic studentName;
  final DateTime date;
  final dynamic session;
  final dynamic reason;
  final bool isJustified;
  final String status;
  final String? justificationPath;
  final dynamic className;
  final int? schoolClassId;

  AttendanceModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.date,
    this.session,
    this.reason,
    required this.isJustified,
    this.status = 'absent',
    this.justificationPath,
    this.className,
    this.schoolClassId,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      studentId: json['student_id'] is String
          ? int.parse(json['student_id'])
          : (json['student_id'] ?? 0),
      studentName: NameParser.parse(json['student']),
      date: DateTime.parse(json['date']),
      session: json['session'],
      reason: json['reason'],
      isJustified: json['is_justified'] == 1 || json['is_justified'] == true,
      status: json['status'] ?? 'absent',
      justificationPath: json['justification_path'],
      className: NameParser.parse(json['school_class']),
      schoolClassId: json['school_class_id'] is String
          ? int.tryParse(json['school_class_id'])
          : json['school_class_id'] ?? json['school_class']?['id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'student': {'name': studentName},
      'date': date.toIso8601String(),
      'session': session,
      'reason': reason,
      'is_justified': isJustified,
      'status': status,
      'justification_path': justificationPath,
    };
  }
}
