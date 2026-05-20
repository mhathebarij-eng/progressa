import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/utils/toast_utils.dart';
import 'package:progressa/core/widgets/base/base_dropdown.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';
import 'package:progressa/core/widgets/base/base_button.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/auth_provider.dart';

class ClassEntryPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? schoolClass;

  const ClassEntryPage({super.key, this.schoolClass});

  @override
  ConsumerState<ClassEntryPage> createState() => _ClassEntryPageState();
}

class _ClassEntryPageState extends ConsumerState<ClassEntryPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  int? _selectedYearId;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    final name = widget.schoolClass?['name'];
    final desc = widget.schoolClass?['description'];

    _nameController = TextEditingController(
      text: name is Map ? name['fr'] ?? '' : name ?? '',
    );
    _descController = TextEditingController(
      text: desc is Map ? desc['fr'] ?? '' : desc ?? '',
    );
    _selectedYearId = widget.schoolClass?['academic_year_id'];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);
    final apiClient = ref.read(apiClientProvider);

    try {
      final data = {
        'name': _nameController.text.trim(),
        'description': _descController.text.trim(),
        'academic_year_id': _selectedYearId,
      };

      final response = widget.schoolClass == null
          ? await apiClient.dio.post('/classes', data: data)
          : await apiClient.dio.put(
              '/classes/${widget.schoolClass!['id']}',
              data: data,
            );

      if (response.statusCode == 201 || response.statusCode == 200) {
        ref.invalidate(classesProvider);
        if (mounted) {
          final message = widget.schoolClass == null
              ? 'Classe ${_nameController.text} créée avec succès'
              : 'Classe mise à jour avec succès';
          ToastUtils.showSuccess(message);
          Navigator.pop(context);
        }
      }
    } catch (_) {
      // Error is handled by ApiClient interceptor
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final academicYearsAsync = ref.watch(academicYearsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.schoolClass == null ? 'Nouvelle Classe' : 'Modifier la Classe',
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
                label: 'Nom de la classe (ex: 3ème B)',
                validator: (val) {
                  if (_nameController.text.isEmpty) {
                    return 'Ce champ est requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              BaseTextField(
                controller: _descController,
                label: 'Description (Optionnel)',
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              academicYearsAsync.when(
                data: (years) => BaseDropdown<int>(
                  value: _selectedYearId,
                  label: 'Année académique',
                  items: years.map((y) {
                    return DropdownMenuItem<int>(
                      value: y.id,
                      child: Text(y.year),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedYearId = val),
                  validator: (val) =>
                      val == null ? 'Ce champ est requis' : null,
                ),
                loading: () => const BaseDropdown<int>(
                  items: [],
                  onChanged: null,
                  label: 'Année académique',
                ),
                error: (e, s) => Text(
                  'Erreur: $e',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
              const SizedBox(height: 40),
              BaseButton(
                text: 'Enregistrer la classe',
                onPressed: _save,
                isLoading: isSaving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
