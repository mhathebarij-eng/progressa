import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/theme/app_theme.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/core/utils/toast_utils.dart';
import 'package:progressa/core/widgets/base/base_dropdown.dart';

class AttendanceEntryPage extends ConsumerStatefulWidget {
  final int? initialClassId;
  final String? initialSubject;
  final String? initialSession;

  const AttendanceEntryPage({
    super.key,
    this.initialClassId,
    this.initialSubject,
    this.initialSession,
  });

  @override
  ConsumerState<AttendanceEntryPage> createState() =>
      _AttendanceEntryPageState();
}

class _AttendanceEntryPageState extends ConsumerState<AttendanceEntryPage> {
  final _formKey = GlobalKey<FormState>();
  int? selectedClassId;
  String? selectedSession;
  // Track status per student: id -> status (default: 'present')
  Map<int, String> studentStatuses = {};
  List<dynamic> classStudents = [];
  bool isLoadingStudents = false;
  DateTime selectedDate = DateTime.now();

  static const _statusOptions = [
    ('present', 'Présent', Icons.check_circle_outline, Colors.green),
    ('absent', 'Absent', Icons.cancel_outlined, Colors.red),
    ('late', 'En retard', Icons.schedule, Colors.orange),
    ('excused', 'Excusé', Icons.verified_outlined, Colors.blue),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialClassId != null) {
      selectedClassId = widget.initialClassId;
      _fetchStudents(widget.initialClassId!);
    }
    if (widget.initialSession != null) {
      selectedSession = widget.initialSession;
    } else if (widget.initialSubject != null) {
      selectedSession =
          '${widget.initialSubject} (${_formatTime(DateTime.now())})';
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _fetchStudents(int classId) async {
    setState(() => isLoadingStudents = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      final response = await apiClient.dio.get('/classes/$classId');
      if (response.statusCode == 200) {
        final students = response.data['students'] ?? [];
        setState(() {
          classStudents = students;
          studentStatuses = {
            for (var s in students) (s['id'] as int): 'present',
          };
        });
      }
    } catch (_) {
      // Error is handled by ApiClient interceptor
    } finally {
      if (mounted) setState(() => isLoadingStudents = false);
    }
  }

  Future<void> _submitAttendance() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedClassId == null) {
      ToastUtils.showWarning('Veuillez sélectionner une classe');
      return;
    }
    if (selectedSession == null || selectedSession!.isEmpty) {
      ToastUtils.showWarning('Veuillez sélectionner une matière');
      return;
    }

    final bulkSubmit = ref.read(submitBulkAttendanceProvider);
    final List<Map<String, dynamic>> attendanceList = studentStatuses.entries
        .map((entry) {
          return {
            'student_id': entry.key,
            'status': entry.value,
            'reason': entry.value == 'absent'
                ? 'Absent lors de la séance'
                : null,
            'is_justified': entry.value == 'excused',
          };
        })
        .toList();

    try {
      final success = await bulkSubmit(
        selectedDate,
        selectedSession,
        selectedClassId,
        attendanceList,
      );
      if (success) {
        ref.invalidate(attendancesProvider);
        if (mounted) {
          ToastUtils.showSuccess('Présence enregistrée avec succès');
          Navigator.pop(context);
        }
      }
    } catch (_) {
      // Error is handled by ApiClient interceptor
    }
  }

  int _countByStatus(String status) {
    return studentStatuses.values.where((s) => s == status).length;
  }

  @override
  Widget build(BuildContext context) {
    final classesAsync = ref.watch(classesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feuille de présence'),
        actions: [
          if (classStudents.isNotEmpty)
            TextButton(
              onPressed: _submitAttendance,
              child: const Text(
                'Envoyer',
                style: TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Détails de la séance',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 16),
              classesAsync.when(
                data: (classes) => BaseDropdown<int>(
                  label: 'Sélectionner une classe',
                  items: classes
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() => selectedClassId = val);
                    if (val != null) _fetchStudents(val);
                  },
                ),
                loading: () => const CircularProgressIndicator(),
                error: (e, s) => const Text('Erreur lors du chargement'),
              ),
              const SizedBox(height: 16),
              ref
                  .watch(subjectsProvider)
                  .when(
                    data: (subjects) => BaseDropdown<int>(
                      label: 'Sélectionner une matière',
                      items: subjects
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.name),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final subject = subjects.firstWhere(
                            (s) => s.id == val,
                          );
                          setState(() => selectedSession = subject.name);
                        }
                      },
                    ),
                    loading: () => const CircularProgressIndicator(),
                    error: (e, s) => const Text('Erreur lors du chargement'),
                  ),
              const SizedBox(height: 32),
              if (isLoadingStudents)
                const Center(child: CircularProgressIndicator())
              else if (classStudents.isNotEmpty) ...[
                const Text(
                  'Présence des élèves',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                // Status summary chips
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _statusOptions.map((opt) {
                    final count = _countByStatus(opt.$1);
                    return Chip(
                      avatar: Icon(opt.$3, color: opt.$4, size: 16),
                      label: Text(
                        '$count ${opt.$2}',
                        style: TextStyle(fontSize: 12, color: opt.$4),
                      ),
                      backgroundColor: opt.$4.withValues(alpha: 0.1),
                      side: BorderSide.none,
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ...classStudents.map((student) {
                  final id = student['id'] as int;
                  final name =
                      student['name'] ??
                      '${student['first_name'] ?? ''} ${student['last_name'] ?? ''}'
                          .trim();
                  final status = studentStatuses[id] ?? 'present';
                  final statusInfo = _statusOptions.firstWhere(
                    (s) => s.$1 == status,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: statusInfo.$4.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                statusInfo.$3,
                                color: statusInfo.$4,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: _statusOptions.map((opt) {
                              final isSelected = status == opt.$1;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        studentStatuses[id] = opt.$1;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? opt.$4.withValues(alpha: 0.15)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isSelected
                                              ? opt.$4
                                              : Theme.of(context).dividerColor
                                                    .withValues(alpha: 0.2),
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            opt.$3,
                                            size: 16,
                                            color: isSelected
                                                ? opt.$4
                                                : Theme.of(
                                                    context,
                                                  ).textTheme.bodySmall?.color,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            opt.$2,
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: isSelected
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                              color: isSelected
                                                  ? opt.$4
                                                  : Theme.of(context)
                                                        .textTheme
                                                        .bodySmall
                                                        ?.color,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
