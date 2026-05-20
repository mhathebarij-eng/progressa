import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/grade_model.dart';
import 'package:progressa/core/widgets/grade/grade_accordion.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/auth_provider.dart';

class GradeListPage extends ConsumerStatefulWidget {
  final int classId;
  final String className;

  const GradeListPage({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  ConsumerState<GradeListPage> createState() => _GradeListPageState();
}

class _GradeListPageState extends ConsumerState<GradeListPage> {
  GroupBy _groupBy = GroupBy.subject;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final isStudentOrParent = user?.role == 'student' || user?.role == 'parent';
    final gradesAsync = ref.watch(classGradesProvider(widget.classId));

    return Scaffold(
      appBar: AppBar(title: Text(widget.className)),
      body: gradesAsync.when(
        data: (grades) {
          final sorted = grades.toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return Column(
            children: [
              // Group-by toggle
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(
                        context,
                      ).dividerColor.withValues(alpha: 0.08),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<GroupBy>(
                      segments: [
                        ButtonSegment(
                          value: GroupBy.subject,
                          label: const Text('Matière'),
                          icon: const Icon(
                            Icons.auto_stories_rounded,
                            size: 18,
                          ),
                        ),
                        if (!isStudentOrParent)
                          ButtonSegment(
                            value: GroupBy.student,
                            label: const Text('Élève'),
                            icon: const Icon(
                              Icons.face_retouching_natural,
                              size: 18,
                            ),
                          ),
                      ],
                      selected: {_groupBy},
                      onSelectionChanged: (v) =>
                          setState(() => _groupBy = v.first),
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        selectedBackgroundColor: Theme.of(context).primaryColor,
                        selectedForegroundColor: Colors.white,
                        foregroundColor: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.color,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: sorted.isEmpty
                    ? _buildEmptyState()
                    : _buildGroupedList(sorted),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_edu_rounded,
            size: 64,
            color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune note disponible',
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

  Widget _buildGroupedList(List<GradeModel> grades) {
    final Map<String, List<GradeModel>> groups = {};
    for (final grade in grades) {
      final raw = _groupBy == GroupBy.subject
          ? grade.subjectName
          : grade.studentName;
      final key = raw;
      final label = key.isNotEmpty ? key : 'Inconnu';
      groups.putIfAbsent(label, () => []).add(grade);
    }

    final keys = groups.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: keys.length,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final key = keys[index];
        final items = groups[key]!;
        return GradeAccordion(
          title: key,
          items: items,
          groupBy: _groupBy,
          color: Theme.of(context).primaryColor,
        );
      },
    );
  }
}
