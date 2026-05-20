import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/timetable_provider.dart';
import 'package:progressa/data/models/timetable_model.dart';
import 'package:progressa/pages/user/user_management_page.dart';
import 'package:progressa/core/widgets/base/base_dropdown.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart'; // Added this import as BaseTextField is used

class TimetableEntryPage extends ConsumerStatefulWidget {
  final TimetableModel? timetable;

  const TimetableEntryPage({super.key, this.timetable});

  @override
  ConsumerState<TimetableEntryPage> createState() => _TimetableEntryPageState();
}

class _TimetableEntryPageState extends ConsumerState<TimetableEntryPage> {
  final _formKey = GlobalKey<FormState>();
  int? _classId;
  int? _subjectId;
  int? _teacherId;
  String _dayOfWeek = 'Monday';
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 9, minute: 0);
  final _roomController = TextEditingController();
  bool _isLoading = false;

  final List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.timetable != null) {
      _dayOfWeek = _days.firstWhere(
        (day) => day.toLowerCase() == widget.timetable!.dayOfWeek.toLowerCase(),
        orElse: () => 'Monday',
      );
      _roomController.text = widget.timetable!.room ?? '';

      final startParts = widget.timetable!.startTime.split(':');
      _startTime = TimeOfDay(
        hour: int.parse(startParts[0]),
        minute: int.parse(startParts[1]),
      );

      final endParts = widget.timetable!.endTime.split(':');
      _endTime = TimeOfDay(
        hour: int.parse(endParts[0]),
        minute: int.parse(endParts[1]),
      );

      _classId = widget.timetable?.classId;
      _subjectId = widget.timetable?.subjectId;
      _teacherId = widget.timetable?.teacherId;
    }
  }

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final hour = tod.hour.toString().padLeft(2, '0');
    final minute = tod.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_classId == null || _subjectId == null || _teacherId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Veuillez sélectionner la classe, la matière et l\'enseignant',
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final apiClient = ref.read(apiClientProvider);

    final data = {
      'school_class_id': _classId,
      'subject_id': _subjectId,
      'teacher_id': _teacherId,
      'day_of_week': _dayOfWeek.toLowerCase(),
      'start_time': _formatTimeOfDay(_startTime),
      'end_time': _formatTimeOfDay(_endTime),
      'room': _roomController.text.trim(),
    };

    try {
      if (widget.timetable == null) {
        await apiClient.dio.post('/timetables', data: data);
      } else {
        await apiClient.dio.put(
          '/timetables/${widget.timetable!.id}',
          data: data,
        );
      }
      ref.invalidate(timetableProvider);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final classesAsync = ref.watch(classesProvider);
    final subjectsAsync = ref.watch(subjectsProvider);
    final teachersAsync = ref.watch(usersProvider('teacher'));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.timetable == null
              ? 'Ajouter à l\'emploi du temps'
              : 'Modifier l\'emploi du temps',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Class Dropdown
              classesAsync.when(
                data: (classes) {
                  return BaseDropdown<int>(
                    value: _classId,
                    label: 'Classes',
                    items: classes
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _classId = val),
                    validator: (val) =>
                        val == null ? 'Ce champ est requis' : null,
                  );
                },
                loading: () => BaseDropdown<int>(
                  items: const [],
                  onChanged: null,
                  label: 'Classes',
                ),
                error: (_, _) => const Text('Erreur de chargement'),
              ),
              const SizedBox(height: 16),

              // Subject Dropdown
              subjectsAsync.when(
                data: (subjects) {
                  return BaseDropdown<int>(
                    value: _subjectId,
                    label: 'Matières',
                    items: subjects
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(s.name),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _subjectId = val),
                    validator: (val) =>
                        val == null ? 'Ce champ est requis' : null,
                  );
                },
                loading: () => BaseDropdown<int>(
                  items: const [],
                  onChanged: null,
                  label: 'Matières',
                ),
                error: (_, _) => const Text('Erreur de chargement'),
              ),
              const SizedBox(height: 16),

              // Teacher Dropdown
              teachersAsync.when(
                data: (teachers) {
                  return BaseDropdown<int>(
                    value: _teacherId,
                    label: 'Enseignants',
                    items: teachers
                        .map(
                          (t) => DropdownMenuItem(
                            value: t.id,
                            child: Text(t.name),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _teacherId = val),
                    validator: (val) =>
                        val == null ? 'Ce champ est requis' : null,
                  );
                },
                loading: () => BaseDropdown<int>(
                  items: const [],
                  onChanged: null,
                  label: 'Enseignants',
                ),
                error: (_, _) => const Text('Erreur de chargement'),
              ),
              const SizedBox(height: 16),

              // Day Dropdown
              BaseDropdown<String>(
                value: _dayOfWeek,
                label: 'Jour de la semaine',
                items: _days
                    .map(
                      (d) => DropdownMenuItem(
                        value: d,
                        child: Text(_getDayName(d.toLowerCase())),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => _dayOfWeek = val!),
              ),
              const SizedBox(height: 24),

              // Time Selection
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: (MediaQuery.of(context).size.width - 64) / 2,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Heure de début',
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: Text(_startTime.format(context)),
                      onTap: () => _selectTime(context, true),
                    ),
                  ),
                  SizedBox(
                    width: (MediaQuery.of(context).size.width - 64) / 2,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Heure de fin',
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: Text(_endTime.format(context)),
                      onTap: () => _selectTime(context, false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Room Input
              BaseTextField(
                controller: _roomController,
                label: 'Salle (Optionnel)',
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        widget.timetable == null
                            ? 'Créer une entrée'
                            : 'Modifier l\'entrée',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDayName(String key) {
    final Map<String, String> days = {
      'monday': 'Lundi',
      'tuesday': 'Mardi',
      'wednesday': 'Mercredi',
      'thursday': 'Jeudi',
      'friday': 'Vendredi',
      'saturday': 'Samedi',
      'sunday': 'Dimanche',
    };
    return days[key.toLowerCase()] ?? key;
  }
}
