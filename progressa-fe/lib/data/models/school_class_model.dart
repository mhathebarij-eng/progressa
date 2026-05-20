import 'package:progressa/data/models/academic_year_model.dart';

class SchoolClassModel {
  final int id;
  final dynamic name;
  final dynamic description;
  final String slug;
  final int? studentsCount;
  final int? academicYearId;
  final AcademicYearModel? academicYear;

  SchoolClassModel({
    required this.id,
    required this.name,
    this.description,
    required this.slug,
    this.studentsCount,
    this.academicYearId,
    this.academicYear,
  });

  factory SchoolClassModel.fromJson(Map<String, dynamic> json) {
    return SchoolClassModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      name: json['name'],
      description: json['description'],
      slug: json['slug']?.toString() ?? '',
      studentsCount: json['students_count'] != null
          ? (json['students_count'] is String
                ? int.parse(json['students_count'])
                : json['students_count'])
          : null,
      academicYearId: json['academic_year_id'] is String
          ? int.tryParse(json['academic_year_id'])
          : json['academic_year_id'],
      academicYear: json['academic_year'] != null
          ? AcademicYearModel.fromJson(
              Map<String, dynamic>.from(json['academic_year']),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'slug': slug,
      'students_count': studentsCount,
      'academic_year_id': academicYearId,
    };
  }
}
