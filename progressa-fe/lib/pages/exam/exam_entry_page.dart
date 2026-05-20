import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:progressa/data/models/exam_model.dart';
import 'package:progressa/data/providers/exam_provider.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/core/utils/toast_utils.dart';
import 'package:progressa/core/widgets/base/base_button.dart';
import 'package:progressa/core/widgets/base/base_dropdown.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';

class ExamEntryPage extends ConsumerStatefulWidget {
  final ExamModel? exam;
  const ExamEntryPage({super.key, this.exam});

  @override
  ConsumerState<ExamEntryPage> createState() => _ExamEntryPageState();
}

class _ExamEntryPageState extends ConsumerState<ExamEntryPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _dateController;
  late TextEditingController _startTimeController;
  late TextEditingController _endTimeController;
  late TextEditingController _roomController;

  int? _selectedClassId;
  int? _selectedSubjectId;
  int? _selectedTermId;
  String? _selectedType;

  DateTime? _selectedDate;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    final title = widget.exam?.title;
    _titleController = TextEditingController(
      text: (title is Map) ? (title['fr'] ?? '') : (title ?? ''),
    );

    final desc = widget.exam?.description;
    _descController = TextEditingController(
      text: (desc is Map) ? (desc['fr'] ?? '') : (desc ?? ''),
    );

    if (widget.exam?.date != null && widget.exam!.date.isNotEmpty) {
      _selectedDate = DateTime.tryParse(widget.exam!.date);
    }

    _dateController = TextEditingController(
      text: _selectedDate != null
          ? DateFormat.yMMMMd('fr').format(_selectedDate!)
          : '',
    );
    _startTimeController = TextEditingController(
      text: widget.exam?.startTime ?? '',
    );
    _endTimeController = TextEditingController(
      text: widget.exam?.endTime ?? '',
    );
    final room = widget.exam?.room;
    _roomController = TextEditingController(
      text: (room is Map) ? (room['fr'] ?? '') : (room?.toString() ?? ''),
    );

    _selectedClassId = widget.exam?.classId;
    _selectedSubjectId = widget.exam?.subjectId;
    _selectedTermId = widget.exam?.termId;
    _selectedType = _normalizeExamType(widget.exam?.type);
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat.yMMMMd('fr').format(picked);
      });
    }
  }

  Future<void> _selectTime(TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        controller.text =
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      final data = {
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'date': _selectedDate != null
            ? DateFormat('yyyy-MM-dd').format(_selectedDate!)
            : null,
        'start_time': _startTimeController.text,
        'end_time': _endTimeController.text,
        'school_class_id': _selectedClassId,
        'subject_id': _selectedSubjectId,
        'academic_term_id': _selectedTermId,
        'type': _selectedType,
        'room': _roomController.text.trim(),
      };

      final response = widget.exam == null
          ? await apiClient.dio.post('/exams', data: data)
          : await apiClient.dio.put('/exams/${widget.exam!.id}', data: data);

      if (response.statusCode == 201 || response.statusCode == 200) {
        ref.invalidate(examsProvider);
        if (mounted) {
          ToastUtils.showSuccess(
            widget.exam == null
                ? 'Examen créé avec succès'
                : 'Examen mis à jour avec succès',
          );
          Navigator.pop(context);
        }
      }
    } catch (_) {
      // Handled by interceptor
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final classesAsync = ref.watch(classesProvider);
    final subjectsAsync = ref.watch(subjectsProvider);
    final termsAsync = ref.watch(academicTermsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.exam == null ? 'Nouvel Examen' : 'Modifier l\'Examen',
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
                controller: _titleController,
                label: 'Titre',
                validator: (val) {
                  if (_titleController.text.isEmpty) {
                    return 'Ce champ est requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              BaseTextField(
                controller: _descController,
                label: 'Description (Optionnel)',
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: BaseTextField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _selectDate,
                      label: 'Date',
                      suffixIcon: const Icon(Icons.calendar_month),
                      validator: (val) => val == null || val.isEmpty
                          ? 'Ce champ est requis'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: BaseTextField(
                      controller: _startTimeController,
                      readOnly: true,
                      onTap: () => _selectTime(_startTimeController),
                      label: 'Heure de début',
                      suffixIcon: const Icon(Icons.access_time),
                      validator: (val) => val == null || val.isEmpty
                          ? 'Ce champ est requis'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: BaseTextField(
                      controller: _endTimeController,
                      readOnly: true,
                      onTap: () => _selectTime(_endTimeController),
                      label: 'Heure de fin',
                      suffixIcon: const Icon(Icons.access_time),
                      validator: (val) => val == null || val.isEmpty
                          ? 'Ce champ est requis'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              classesAsync.when(
                data: (classes) => BaseDropdown<int>(
                  value: _selectedClassId,
                  label: 'Classes',
                  items: classes
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedClassId = val),
                  validator: (val) =>
                      val == null ? 'Ce champ est requis' : null,
                ),
                loading: () => BaseDropdown<int>(
                  items: const [],
                  onChanged: null,
                  label: 'Classes',
                ),
                error: (e, _) => Text('Error: $e'),
              ),
              const SizedBox(height: 20),
              subjectsAsync.when(
                data: (subjects) => BaseDropdown<int>(
                  value: _selectedSubjectId,
                  label: 'Matières',
                  items: subjects
                      .map(
                        (s) =>
                            DropdownMenuItem(value: s.id, child: Text(s.name)),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedSubjectId = val),
                  validator: (val) =>
                      val == null ? 'Ce champ est requis' : null,
                ),
                loading: () => BaseDropdown<int>(
                  items: const [],
                  onChanged: null,
                  label: 'Matières',
                ),
                error: (e, _) => Text('Error: $e'),
              ),
              const SizedBox(height: 20),
              termsAsync.when(
                data: (terms) => BaseDropdown<int>(
                  value: _selectedTermId,
                  label: 'Période',
                  items: terms
                      .map(
                        (t) =>
                            DropdownMenuItem(value: t.id, child: Text(t.name)),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedTermId = val),
                ),
                loading: () => BaseDropdown<int>(
                  items: const [],
                  onChanged: null,
                  label: 'Période',
                ),
                error: (e, _) => Text('Error: $e'),
              ),
              const SizedBox(height: 20),
              BaseDropdown<String>(
                value: _selectedType,
                label: 'Type d\'examen',
                items:
                    [
                      'exam_controle',
                      'exam_synthese',
                      'exam_ecrit',
                      'exam_oral',
                      'exam_pratique',
                    ].map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(_getExamTypeName(type)),
                      );
                    }).toList(),
                onChanged: (val) => setState(() => _selectedType = val),
                validator: (val) => val == null ? 'Ce champ est requis' : null,
              ),
              const SizedBox(height: 20),
              BaseTextField(
                controller: _roomController,
                label: 'Salle (Optionnel)',
              ),
              const SizedBox(height: 40),
              BaseButton(
                text: 'Enregistrer l\'examen',
                onPressed: _save,
                isLoading: isSaving,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _normalizeExamType(String? type) {
    if (type == null || type.isEmpty) return 'exam_ecrit';
    final lower = type.toLowerCase();
    if (lower.startsWith('exam_')) return lower;
    if (lower == 'controle') return 'exam_controle';
    if (lower == 'synthese') return 'exam_synthese';
    if (lower == 'ecrit') return 'exam_ecrit';
    if (lower == 'oral') return 'exam_oral';
    if (lower == 'pratique') return 'exam_pratique';
    return 'exam_ecrit';
  }

  String _getExamTypeName(String key) {
    final Map<String, String> types = {
      'exam_controle': 'Contrôle',
      'exam_synthese': 'Synthèse',
      'exam_ecrit': 'Écrit',
      'exam_oral': 'Oral',
      'exam_pratique': 'Pratique',
    };
    return types[key] ?? key;
  }
}
