import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/user_model.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/pages/user/user_management_page.dart';
import 'package:progressa/core/utils/validators.dart';
import 'package:progressa/core/utils/toast_utils.dart';

import 'package:progressa/data/providers/academic_period_provider.dart';
import 'package:progressa/data/models/academic_year_model.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';
import 'package:progressa/core/widgets/base/base_button.dart';
import 'package:progressa/core/widgets/user/parent_fields_section.dart';
import 'package:progressa/core/widgets/user/student_fields_section.dart';

import 'package:progressa/core/widgets/base/base_dropdown.dart';

class UserEntryPage extends ConsumerStatefulWidget {
  final UserModel? user;
  final String defaultRole;

  const UserEntryPage({super.key, this.user, required this.defaultRole});

  @override
  ConsumerState<UserEntryPage> createState() => _UserEntryPageState();
}

class _UserEntryPageState extends ConsumerState<UserEntryPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _fatherNameController;
  late TextEditingController _motherNameController;
  late TextEditingController _studentUniqueIdController;
  late TextEditingController _fatherCinController;
  late TextEditingController _motherCinController;
  late String _selectedRole;
  int? _selectedClassId;
  int? _selectedParentId;
  Set<int> _selectedChildIds = {};
  DateTime? _birthDate;
  late TextEditingController _birthDateController;

  bool _isLoading = false;

  String _formatBirthDateForApi(DateTime d) =>
      d.toIso8601String().split('T').first;
  String _formatBirthDateForDisplay(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  void initState() {
    super.initState();
    final name = widget.user?.name;
    String nameText = '';
    if (name is Map) {
      nameText = name['fr'] ?? '';
    } else if (name is String) {
      nameText = name;
    }
    _nameController = TextEditingController(text: nameText);
    _emailController = TextEditingController(text: widget.user?.email ?? '');
    _passwordController = TextEditingController();
    // Father Name Initialization
    final fatherName = widget.user?.fatherName;
    String fatherText = '';
    if (fatherName is Map) {
      fatherText = fatherName['fr'] ?? '';
    } else if (fatherName is String) {
      fatherText = fatherName;
    }
    _fatherNameController = TextEditingController(text: fatherText);

    // Mother Name Initialization
    final motherName = widget.user?.motherName;
    String motherText = '';
    if (motherName is Map) {
      motherText = motherName['fr'] ?? '';
    } else if (motherName is String) {
      motherText = motherName;
    }
    _motherNameController = TextEditingController(text: motherText);
    _studentUniqueIdController = TextEditingController(
      text: widget.user?.studentUniqueId ?? '',
    );
    _fatherCinController = TextEditingController(
      text: widget.user?.fatherCin ?? '',
    );
    _motherCinController = TextEditingController(
      text: widget.user?.motherCin ?? '',
    );
    _selectedRole = widget.user?.role ?? widget.defaultRole;
    if (widget.user?.classes.isNotEmpty ?? false) {
      _selectedClassId = widget.user!.classes.first.id;
    }
    if (widget.user?.parents.isNotEmpty ?? false) {
      _selectedParentId = widget.user!.parents.first.id;
    }
    _selectedChildIds = (widget.user?.children ?? []).map((c) => c.id).toSet();
    if (widget.user?.birthDate != null) {
      _birthDate = DateTime.tryParse(widget.user!.birthDate!);
    }

    _birthDateController = TextEditingController(
      text: _birthDate != null ? _formatBirthDateForDisplay(_birthDate!) : '',
    );
  }

  @override
  void dispose() {
    _birthDateController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _fatherNameController.dispose();
    _motherNameController.dispose();
    _studentUniqueIdController.dispose();
    _fatherCinController.dispose();
    _motherCinController.dispose();
    super.dispose();
  }

  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedRole == 'student' && _birthDate == null) {
      ToastUtils.showError('La date de naissance est requise pour un élève.');
      return;
    }

    setState(() => _isLoading = true);
    final apiClient = ref.read(apiClientProvider);

    try {
      final data = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'role': _selectedRole,
        'father_name': _selectedRole == 'parent'
            ? _fatherNameController.text.trim()
            : null,
        'mother_name': _selectedRole == 'parent'
            ? _motherNameController.text.trim()
            : null,
        'parents': _selectedParentId != null ? [_selectedParentId!] : [],
        'children': _selectedChildIds.toList(),

        'custom_id': _selectedRole == 'student'
            ? _studentUniqueIdController.text.trim()
            : null,
        'birth_date': _selectedRole == 'student' && _birthDate != null
            ? _formatBirthDateForApi(_birthDate!)
            : null,
        'father_cin': _selectedRole == 'parent'
            ? _fatherCinController.text.trim()
            : null,
        'mother_cin': _selectedRole == 'parent'
            ? _motherCinController.text.trim()
            : null,
      };

      int? userId = widget.user?.id;

      if (widget.user == null) {
        data['password'] = _passwordController.text;
        final response = await apiClient.dio.post('/users', data: data);
        if (response.statusCode == 201) {
          userId = response.data['id'];
        }
      } else {
        await apiClient.dio.put('/users/${widget.user!.id}', data: data);
      }

      // Handle Enrollment if it's a student
      if (_selectedRole == 'student' &&
          _selectedClassId != null &&
          userId != null) {
        final activePeriod = await ref.read(activePeriodProvider.future);
        final academicYearId = (activePeriod['year'] as AcademicYearModel?)?.id;

        await apiClient.dio.post(
          '/enrollments',
          data: {
            'student_id': userId,
            'school_class_id': _selectedClassId,
            'academic_year_id': academicYearId, // Use dynamic ID
          },
        );
      }

      ref.invalidate(usersProvider(_selectedRole));
      if (_selectedRole == 'student') {
        ref.invalidate(classesProvider); // Invalidate classes to update counts
      }

      if (mounted) {
        ToastUtils.showSuccess(
          widget.user == null
              ? 'Utilisateur créé avec succès'
              : 'Utilisateur mis à jour avec succès',
        );
        Navigator.pop(context);
      }
    } catch (_) {
      // Error is handled by ApiClient interceptor
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.user == null
              ? 'Nouvel utilisateur'
              : 'Modifier l\'utilisateur',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseTextField(
                controller: _nameController,
                label: _selectedRole == 'parent'
                    ? 'Nom du compte / de la famille'
                    : 'Nom complet',
                validator: (v) {
                  if (_nameController.text.isEmpty) {
                    final field = _selectedRole == 'parent'
                        ? 'Nom du compte / de la famille'
                        : 'Nom complet';
                    return '$field est requis';
                  }
                  return null;
                },
              ),

              if (_selectedRole == 'parent') ...[
                ParentFieldsSection(
                  fatherNameController: _fatherNameController,
                  motherNameController: _motherNameController,
                  fatherCinController: _fatherCinController,
                  motherCinController: _motherCinController,
                  selectedChildIds: _selectedChildIds,
                  onChildrenChanged: (newSelection) {
                    setState(() {
                      _selectedChildIds = newSelection;
                    });
                  },
                ),
              ],
              const SizedBox(height: 16),
              BaseTextField(
                label: 'Adresse e-mail',
                controller: _emailController,
                prefixIcon: Icons.email,
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              if (widget.user == null) ...[
                BaseTextField(
                  label: 'Mot de passe',
                  controller: _passwordController,
                  obscureText: true,
                  prefixIcon: Icons.lock,
                  validator: (v) => Validators.minLength(v, 8, 'Mot de passe'),
                ),
                const SizedBox(height: 16),
              ],
              BaseDropdown<String>(
                value: _selectedRole,
                label: 'Rôle assigné',
                items: ['admin', 'teacher', 'student', 'parent']
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(_getRoleName(r).toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (String? v) => setState(() => _selectedRole = v!),
              ),
              if (_selectedRole == 'student') ...[
                StudentFieldsSection(
                  studentUniqueIdController: _studentUniqueIdController,
                  birthDate: _birthDate,
                  birthDateController: _birthDateController,
                  onBirthDateChanged: (d) => setState(() {
                    _birthDate = d;
                    _birthDateController.text =
                        d != null ? _formatBirthDateForDisplay(d) : '';
                  }),
                  selectedClassId: _selectedClassId,
                  selectedParentId: _selectedParentId,
                  onClassChanged: (v) => setState(() => _selectedClassId = v),
                  onParentChanged: (v) => setState(() => _selectedParentId = v),
                ),
              ],

              const SizedBox(height: 40),
              BaseButton(
                text: widget.user == null
                    ? 'CRÉER L\'UTILISATEUR'
                    : 'METTRE À JOUR L\'UTILISATEUR',
                onPressed: _saveUser,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRoleName(String role) {
    switch (role) {
      case 'admin':
        return 'Administrateur';
      case 'teacher':
        return 'Enseignant';
      case 'student':
        return 'Élève';
      case 'parent':
        return 'Parent';
      default:
        return 'Utilisateur';
    }
  }
}
