import 'package:progressa/data/models/school_class_model.dart';

import 'package:progressa/data/models/subject_model.dart';
import 'package:progressa/data/models/child_model.dart';

class UserModel {
  final int id;
  final dynamic firstName; // Map or String
  final dynamic lastName; // Map or String
  final String email;
  final String role;
  final List<SubjectModel> subjects;
  final List<SchoolClassModel> classes;
  final List<ChildModel> children;
  final List<ChildModel> parents;
  final dynamic fatherName;
  final dynamic motherName;
  final String? studentUniqueId;
  /// ISO date from `student_profile.birth_date` (YYYY-MM-DD)
  final String? birthDate;
  final String? fatherCin;
  final String? motherCin;

  final Map<String, dynamic>? preferences;
  final bool isTwoFactorEnabled;
  final String? phone;
  final String? gender;
  final String? avatar;
  final String status;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    this.subjects = const [],
    this.classes = const [],
    this.children = const [],
    this.parents = const [],
    this.fatherName,
    this.motherName,
    this.studentUniqueId,
    this.birthDate,
    this.fatherCin,
    this.motherCin,

    this.preferences,
    this.isTwoFactorEnabled = false,
    this.phone,
    this.gender,
    this.avatar,
    this.status = 'active',
  });

  // Backward compatibility getter for 'name' if UI uses it
  dynamic get name {
    // If both are maps (localized)
    if (firstName is Map || lastName is Map) {
      final Map<String, String> combined = {};
      final fnMap = firstName is Map
          ? Map<String, dynamic>.from(firstName)
          : {'en': firstName.toString()};
      final lnMap = lastName is Map
          ? Map<String, dynamic>.from(lastName)
          : {'en': lastName.toString()};

      final allKeys = {...fnMap.keys, ...lnMap.keys};
      for (final key in allKeys) {
        final f =
            fnMap[key]?.toString() ??
            fnMap.values.firstOrNull?.toString() ??
            '';
        final l =
            lnMap[key]?.toString() ??
            lnMap.values.firstOrNull?.toString() ??
            '';
        combined[key] = '$f $l'.trim();
      }
      return combined;
    }

    // Default string case
    final f = firstName?.toString() ?? '';
    final l = lastName?.toString() ?? '';
    return '$f $l'.trim();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      firstName: json['first_name'] ?? json['name'],
      lastName: json['last_name'] ?? {},
      email: json['email']?.toString() ?? '',
      role: json['role'] is Map
          ? json['role']['slug']?.toString() ?? 'student'
          : json['role']?.toString() ?? 'student',
      subjects: json['taught_subjects'] != null
          ? (json['taught_subjects'] as List)
                .map((s) => SubjectModel.fromJson(Map<String, dynamic>.from(s)))
                .toList()
          : [],
      classes: (() {
        final List? taught = json['taught_classes'] as List?;
        final List? enrolled = json['classes'] as List?;
        final List raw = (taught != null && taught.isNotEmpty)
            ? taught
            : (enrolled ?? []);
        return raw
            .map<SchoolClassModel>(
              (c) => SchoolClassModel.fromJson(Map<String, dynamic>.from(c)),
            )
            .toList();
      })(),
      children: json['children'] != null
          ? (json['children'] as List)
                .map((c) => ChildModel.fromJson(Map<String, dynamic>.from(c)))
                .toList()
          : [],
      parents: json['parents'] != null
          ? (json['parents'] as List)
                .map((c) => ChildModel.fromJson(Map<String, dynamic>.from(c)))
                .toList()
          : [],
      fatherName: json['parent_profile']?['father_name'] ?? json['father_name'],
      motherName: json['parent_profile']?['mother_name'] ?? json['mother_name'],
      studentUniqueId:
          (json['student_profile']?['custom_id'] ??
                  json['studentProfile']?['custom_id'] ??
                  json['custom_id'])
              ?.toString(),
      birthDate:
          json['student_profile']?['birth_date']?.toString() ??
          json['studentProfile']?['birth_date']?.toString(),
      fatherCin: json['parent_profile']?['father_cin'] ?? json['father_cin'],
      motherCin: json['parent_profile']?['mother_cin'] ?? json['mother_cin'],

      preferences: json['preferences'] != null
          ? (json['preferences'] as Map<String, dynamic>)
          : null,
      isTwoFactorEnabled: json['two_factor_confirmed_at'] != null,
      phone: json['phone']?.toString(),
      gender: json['gender']?.toString(),
      avatar: json['avatar']?.toString(),
      status: json['status']?.toString() ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'role': role,
      'taught_subjects': subjects
          .map(
            (SubjectModel s) => {
              'id': s.id,
              'name': s.name,
              'slug': s.slug,
              'code': s.code,
            },
          )
          .toList(),
      'taught_classes': classes
          .map((SchoolClassModel c) => {'id': c.id, 'name': c.name})
          .toList(),
      'children': children
          .map((ChildModel c) => {'id': c.id, 'name': c.name, 'email': c.email})
          .toList(),
      'parents': parents
          .map((ChildModel c) => {'id': c.id, 'name': c.name, 'email': c.email})
          .toList(),
      'father_name': fatherName,
      'mother_name': motherName,
      'custom_id': studentUniqueId,
      'birth_date': birthDate,
      'father_cin': fatherCin,
      'mother_cin': motherCin,
      'preferences': preferences,
      'two_factor_confirmed_at': isTwoFactorEnabled
          ? DateTime.now().toIso8601String()
          : null,
      'phone': phone,
      'gender': gender,
      'avatar': avatar,
      'status': status,
    };
  }
}
