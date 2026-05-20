import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/pages/attendance/attendance_entry_page.dart';
import 'package:progressa/pages/attendance/attendance_list_page.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/attendance_model.dart';
import 'package:progressa/data/models/school_class_model.dart';

import 'package:progressa/data/providers/live_session_provider.dart';

class AttendanceClassListPage extends ConsumerWidget {
  const AttendanceClassListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendancesAsync = ref.watch(attendancesProvider);
    final classesAsync = ref.watch(classesProvider);
    final user = ref.watch(authStateProvider).value;
    final isTeacher = user?.role == 'teacher' || user?.role == 'admin';

    return Scaffold(
      appBar: AppBar(title: const Text('Présence')),
      floatingActionButton: const LiveSessionButton(),
      body: classesAsync.when(
        data: (classes) => attendancesAsync.when(
          data: (attendances) {
            // Group attendances by class name
            final Map<String, List<AttendanceModel>> classBuckets = {};
            for (final attendance in attendances) {
              final className = attendance.className;
              if (className.isNotEmpty) {
                classBuckets.putIfAbsent(className, () => []).add(attendance);
              }
            }

            // If admin, show all classes.
            // If teacher, show only assigned classes.
            // If student/parent, only show classes where they have records.
            final isAdmin = user?.role == 'admin';

            final List<SchoolClassModel> displayClasses = isAdmin
                ? classes
                : isTeacher
                ? user?.classes ?? []
                : classes.where((c) {
                    final name = c.name;
                    return classBuckets.containsKey(name);
                  }).toList();

            if (displayClasses.isEmpty) {
              return const Center(child: Text('Aucun enregistrement'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: displayClasses.length,
              itemBuilder: (context, index) {
                final cls = displayClasses[index];
                final className = cls.name;
                final classAttendances = classBuckets[className] ?? [];

                // Count unique students from attendances
                final uniqueStudents = <int>{};
                for (final a in classAttendances) {
                  uniqueStudents.add(a.studentId);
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
                          builder: (_) => AttendanceListPage(
                            className: className,
                            attendances: classAttendances,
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
                                            '${cls.studentsCount ?? uniqueStudents.length}',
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
                                            Icons.event_note_rounded,
                                            size: 14,
                                            color: Theme.of(
                                              context,
                                            ).textTheme.bodySmall?.color,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${classAttendances.length}',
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
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
      ),
    );
  }
}

class LiveSessionButton extends ConsumerWidget {
  const LiveSessionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveSessionAsync = ref.watch(liveSessionProvider);

    return liveSessionAsync.when(
      data: (session) {
        if (session == null) {
          return const SizedBox.shrink();
        }
        return FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AttendanceEntryPage(
                  initialClassId: session.classId,
                  initialSubject: session.subjectName is String
                      ? session.subjectName
                      : session.subjectName['fr'],
                ),
              ),
            );
          },
          label: Text('Commencer la classe - ${session.className}'),
          icon: const Icon(Icons.class_),
          backgroundColor: Theme.of(context).primaryColor,
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, s) => const SizedBox.shrink(),
    );
  }
}
