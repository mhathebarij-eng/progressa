import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/grade_model.dart';
import 'package:progressa/pages/grade/grade_entry_page.dart';
import 'package:progressa/pages/grade/grade_list_page.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/models/school_class_model.dart';
import 'package:progressa/core/widgets/base/base_skeleton.dart';

class GradeClassListPage extends ConsumerWidget {
  const GradeClassListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gradesAsync = ref.watch(gradesProvider);
    final classesAsync = ref.watch(classesProvider);
    final user = ref.watch(authStateProvider).value;
    final isTeacher = user?.role == 'teacher' || user?.role == 'admin';

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: user?.role == 'teacher'
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GradeEntryPage()),
              ),
              backgroundColor: Theme.of(context).primaryColor,
              icon: const Icon(Icons.add_task, color: Colors.white),
              label: Text(
                'Ajouter des notes',
                style: const TextStyle(color: Colors.white),
              ),
            )
          : null,
      body: classesAsync.when(
        data: (classes) => gradesAsync.when(
          data: (grades) {
            // Group grades by class ID
            final Map<int, List<GradeModel>> classBuckets = {};
            for (final grade in grades) {
              if (grade.schoolClassId != null) {
                classBuckets
                    .putIfAbsent(grade.schoolClassId!, () => [])
                    .add(grade);
              }
            }

            // If teacher/admin, show all classes (from classesProvider).
            // If student/parent, only show classes where they have grades.
            final List<SchoolClassModel> displayClasses = isTeacher
                ? classes
                : classes.where((c) => classBuckets.containsKey(c.id)).toList();

            if (displayClasses.isEmpty) {
              return Center(child: const Text('Aucune note disponible'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: displayClasses.length,
              itemBuilder: (context, index) {
                final cls = displayClasses[index];
                final className = cls.name;
                final classGrades = classBuckets[cls.id] ?? [];

                // Count unique students from grades
                final uniqueStudentsInGrades = <int>{};
                for (final g in classGrades) {
                  uniqueStudentsInGrades.add(g.studentId);
                }

                final accentColor = Theme.of(context).primaryColor;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GradeListPage(
                            classId: cls.id,
                            className: className,
                          ),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    className,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 16,
                                    runSpacing: 4,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.people_outline,
                                            size: 14,
                                            color: Theme.of(
                                              context,
                                            ).textTheme.bodySmall?.color,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${cls.studentsCount ?? uniqueStudentsInGrades.length}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Theme.of(
                                                context,
                                              ).textTheme.bodySmall?.color,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.assignment_outlined,
                                            size: 14,
                                            color: Theme.of(
                                              context,
                                            ).textTheme.bodySmall?.color,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${classGrades.length}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Theme.of(
                                                context,
                                              ).textTheme.bodySmall?.color,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall?.color,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, s) => Center(child: Text('Erreur: $e')),
        ),
        loading: () => Padding(
          padding: const EdgeInsets.all(20),
          child: BaseSkeletonList(itemCount: 6, itemHeight: 100),
        ),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
      ),
    );
  }
}
