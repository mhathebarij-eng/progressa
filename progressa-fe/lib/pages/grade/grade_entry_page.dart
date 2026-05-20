import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/user_model.dart';
import 'package:progressa/core/utils/toast_utils.dart';
import 'package:progressa/data/providers/academic_period_provider.dart';
import 'package:progressa/data/models/academic_term_model.dart';
import 'package:progressa/data/models/school_class_model.dart';
import 'package:progressa/data/models/subject_model.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';
import 'package:progressa/core/widgets/base/base_dropdown.dart';
import 'package:progressa/core/utils/name_parser.dart';

class GradeEntryPage extends ConsumerStatefulWidget {
  const GradeEntryPage({super.key});

  @override
  ConsumerState<GradeEntryPage> createState() => _GradeEntryPageState();
}

class _GradeEntryPageState extends ConsumerState<GradeEntryPage> {
  int? selectedClassId;
  int? selectedSubjectId;
  String? selectedTermId;
  String selectedExamType = 'exam_ecrit';
  Map<int, double> grades = {};
  Map<int, String> comments = {};
  List<dynamic> classStudents = [];
  bool isLoadingStudents = false;

  Future<void> _fetchStudents(int classId) async {
    setState(() => isLoadingStudents = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      final response = await apiClient.dio.get('/classes/$classId');
      if (response.statusCode == 200) {
        setState(() {
          classStudents = response.data['students'] ?? [];
          grades = {for (var s in classStudents) s['id']: 0.0};
        });
      }
    } catch (_) {
      // Error is handled by ApiClient interceptor
    } finally {
      if (mounted) setState(() => isLoadingStudents = false);
    }
  }

  Future<void> _submitGrades() async {
    if (selectedSubjectId == null) {
      ToastUtils.showWarning('Veuillez sélectionner une matière');
      return;
    }

    final bulkSubmit = ref.read(submitBulkGradesProvider);
    final List<Map<String, dynamic>> gradesList = classStudents.map((s) {
      final id = s['id'] as int;
      return {
        'student_id': id,
        'score': grades[id] ?? 0.0,
        'comments': comments[id] ?? '',
      };
    }).toList();

    try {
      final activePeriod = await ref.read(activePeriodProvider.future);
      final termId = (activePeriod['term'] as AcademicTermModel?)?.id;

      final success = await bulkSubmit(
        selectedSubjectId!,
        termId,
        selectedClassId,
        _getExamTypeName(selectedExamType),
        gradesList,
      );
      if (success) {
        if (mounted) {
          ToastUtils.showSuccess('Notes enregistrées avec succès');
          Navigator.pop(context);
        }
      }
    } catch (_) {
      // Error is handled by ApiClient interceptor
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value!;
    final themePrimaryColor = Theme.of(context).primaryColor;

    int gradedCount = grades.values.where((v) => v > 0).length;
    double progress = classStudents.isEmpty
        ? 0
        : gradedCount / classStudents.length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Saisir les notes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      floatingActionButton: classStudents.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _submitGrades,
              backgroundColor: themePrimaryColor,
              elevation: 4,
              icon: const Icon(Icons.send_rounded, color: Colors.white),
              label: Text(
                'Enregistrer les notes',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildConfigCard(context, user, themePrimaryColor),
                  if (classStudents.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildProgressSection(
                      context,
                      gradedCount,
                      progress,
                      themePrimaryColor,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isLoadingStudents)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (classStudents.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final student = classStudents[index];
                  return _buildStudentCard(context, student, themePrimaryColor);
                }, childCount: classStudents.length),
              ),
            )
          else
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(context),
            ),
        ],
      ),
    );
  }

  Widget _buildConfigCard(
    BuildContext context,
    UserModel user,
    Color primaryColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.tune_rounded, size: 20, color: primaryColor),
            const SizedBox(width: 8),
            Text(
              'Sélection',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Consumer(
          builder: (context, ref, child) {
            final isAdmin = user.role == 'admin';
            final classesAsync = ref.watch(classesProvider);

            final availableClasses = isAdmin
                ? (classesAsync.value ?? [])
                : user.classes;

            return BaseDropdown<int>(
              value: selectedClassId,
              label: 'Sélectionner une classe',
              items: availableClasses
                  .map<DropdownMenuItem<int>>(
                    (SchoolClassModel c) =>
                        DropdownMenuItem<int>(value: c.id, child: Text(c.name)),
                  )
                  .toList(),
              onChanged: (val) {
                setState(() => selectedClassId = val);
                if (val != null) _fetchStudents(val);
              },
            );
          },
        ),
        const SizedBox(height: 12),
        BaseDropdown<int>(
          value: selectedSubjectId,
          label: 'Sélectionner une matière',
          items: user.subjects
              .map<DropdownMenuItem<int>>(
                (SubjectModel s) =>
                    DropdownMenuItem<int>(value: s.id, child: Text(s.name)),
              )
              .toList(),
          onChanged: (val) => setState(() => selectedSubjectId = val),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: selectedExamType,
          decoration: InputDecoration(
            labelText: 'Type d\'examen',
            prefixIcon: Icon(
              Icons.assignment_outlined,
              size: 20,
              color: primaryColor,
            ),
          ),
          items:
              [
                    'exam_controle',
                    'exam_synthese',
                    'exam_ecrit',
                    'exam_oral',
                    'exam_pratique',
                  ]
                  .map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Text(_getExamTypeName(t)),
                    ),
                  )
                  .toList(),
          onChanged: (val) =>
              setState(() => selectedExamType = val ?? 'exam_ecrit'),
        ),
        const SizedBox(height: 16),
        ref
            .watch(activePeriodProvider)
            .when(
              data: (period) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_repeat_rounded,
                    size: 16,
                    color: primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Session: ${period['term']?.name ?? 'Aucune session active'}',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              loading: () => const SizedBox(),
              error: (e, s) => const SizedBox(),
            ),
      ],
    );
  }

  Widget _buildProgressSection(
    BuildContext context,
    int gradedCount,
    double progress,
    Color primaryColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Liste des notes (0-20)',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              '$gradedCount / ${classStudents.length}',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: primaryColor.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildStudentCard(
    BuildContext context,
    dynamic student,
    Color primaryColor,
  ) {
    final id = student['id'] as int;
    final name = NameParser.parse(student);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${student['student_profile']?['custom_id'] ?? student['id']}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 80,
                child: BaseTextField(
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  hint: '0.0',
                  textAlign: TextAlign.center,
                  onChanged: (val) {
                    final score = double.tryParse(val);
                    setState(() {
                      if (score != null) {
                        grades[id] = score;
                      } else {
                        grades[id] = 0.0;
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.school_outlined,
            size: 64,
            color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune donnée',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _getExamTypeName(String type) {
    final Map<String, String> types = {
      'exam_controle': 'Contrôle',
      'exam_synthese': 'Synthèse',
      'exam_ecrit': 'Écrit',
      'exam_oral': 'Oral',
      'exam_pratique': 'Pratique',
    };
    return types[type] ?? type;
  }
}
