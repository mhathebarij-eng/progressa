class ExamModel {
  final int id;
  final dynamic title;
  final dynamic description;
  final String date;
  final String startTime;
  final String endTime;
  final dynamic subjectName;
  final dynamic className;
  final dynamic term;
  final dynamic type;
  final dynamic room;
  final int? classId;
  final int? subjectId;
  final int? termId;

  ExamModel({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.subjectName,
    required this.className,
    this.term,
    required this.type,
    this.room,
    this.classId,
    this.subjectId,
    this.termId,
  });

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      title: json['title'],
      description: json['description'],
      date: json['date'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      subjectName: json['subject']?['name'],
      className: json['school_class']?['name'],
      term: json['term'],
      type: json['type'],
      room: json['room'],
      classId: json['school_class_id'] ?? json['school_class']?['id'],
      subjectId: json['subject_id'] ?? json['subject']?['id'],
      termId: json['academic_term_id'] ?? json['term']?['id'],
    );
  }
}
