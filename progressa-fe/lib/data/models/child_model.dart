import 'package:progressa/core/utils/name_parser.dart';

class ChildModel {
  final int id;
  final dynamic name;
  final String email;

  ChildModel({required this.id, required this.name, required this.email});

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      name: NameParser.parse(json),
      email: json['email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email};
  }
}
