class SubjectModel {
  final int id;
  final dynamic name;
  final String? code;
  final String slug;

  SubjectModel({
    required this.id,
    required this.name,
    this.code,
    required this.slug,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      name: json['name'],
      code: json['code']?.toString(),
      slug: json['slug']?.toString() ?? '',
    );
  }
}
