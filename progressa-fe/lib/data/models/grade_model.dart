import 'package:progressa/core/utils/name_parser.dart';

class GradeModel {
  final int id;
  final int studentId;
  final dynamic studentName;
  final dynamic subjectName;
  final double score;
  final dynamic term;
  final dynamic comments;
  final int? schoolClassId;
  final dynamic className;
  final dynamic academicYear;
  final dynamic description;
  final int? examId;
  final DateTime createdAt;

  GradeModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subjectName,
    required this.score,
    required this.term,
    this.comments,
    this.schoolClassId,
    this.className,
    this.academicYear,
    this.description,
    this.examId,
    required this.createdAt,
  });

  factory GradeModel.fromJson(Map<String, dynamic> json) {
    return GradeModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      studentId: json['student_id'] is String
          ? int.parse(json['student_id'])
          : (json['student_id'] ?? 0),
      studentName: NameParser.parse(json['student']),
      subjectName: json['subject']?['name'],
      score: json['score'] is String
          ? double.parse(json['score'])
          : (json['score'] as num?)?.toDouble() ?? 0.0,
      term:
          json['academic_term']?['name'] ??
          json['term']?['name'] ??
          json['term'],
      comments: json['comments'],
      schoolClassId: json['school_class_id'] is String
          ? int.tryParse(json['school_class_id'])
          : json['school_class_id'],
      className: json['school_class']?['name'],
      academicYear:
          json['academic_term']?['academic_year']?['year'] ??
          json['academic_term']?['academic_year']?['name'] ??
          json['academic_year']?['year'] ??
          json['academic_year']?['name'] ??
          json['academic_year'],
      description: json['description'],
      examId: json['exam_id'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'student': {'name': studentName},
      'subject': {'name': subjectName},
      'score': score,
      'term': term,
      'comments': comments,
      'school_class_id': schoolClassId,
      'school_class': {'name': className},
      'academic_year': academicYear,
      'description': description,
      'exam_id': examId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
