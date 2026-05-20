import 'package:progressa/data/models/academic_term_model.dart';

class AcademicYearModel {
  final int id;
  final String year;
  final bool isCurrent;
  final List<AcademicTermModel> terms;

  AcademicYearModel({
    required this.id,
    required this.year,
    required this.isCurrent,
    required this.terms,
  });

  factory AcademicYearModel.fromJson(Map<String, dynamic> json) {
    return AcademicYearModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      year: json['year']?.toString() ?? '',
      isCurrent: json['is_current'] == 1 || json['is_current'] == true,
      terms: json['terms'] != null
          ? (json['terms'] as List)
                .map(
                  (t) =>
                      AcademicTermModel.fromJson(Map<String, dynamic>.from(t)),
                )
                .toList()
          : [],
    );
  }
}
