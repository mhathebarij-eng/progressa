class AcademicTermModel {
  final int id;
  final dynamic name;
  final int academicYearId;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCurrent;

  AcademicTermModel({
    required this.id,
    required this.name,
    required this.academicYearId,
    required this.startDate,
    required this.endDate,
    required this.isCurrent,
  });

  factory AcademicTermModel.fromJson(Map<String, dynamic> json) {
    return AcademicTermModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      name: json['name'],
      academicYearId: json['academic_year_id'] is String
          ? int.parse(json['academic_year_id'])
          : (json['academic_year_id'] ?? 0),
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      isCurrent: json['is_current'] == 1 || json['is_current'] == true,
    );
  }
}
