import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/theme/app_theme.dart';
import 'package:progressa/pages/grade/grade_class_list_page.dart';
import 'package:progressa/pages/attendance/attendance_class_list_page.dart';
import 'package:progressa/pages/exam/exam_class_list_page.dart';
import 'package:progressa/pages/timetable/timetable_view_page.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/exam_provider.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/pages/grade/grade_list_page.dart';
import 'package:progressa/pages/attendance/attendance_list_page.dart';
import 'package:progressa/data/models/grade_model.dart';
import 'package:progressa/data/models/attendance_model.dart';
import 'package:progressa/core/widgets/base/base_stat_card.dart';
import 'package:progressa/core/widgets/base/base_skeleton.dart';

class HomeStatsGrid extends ConsumerWidget {
  const HomeStatsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ref
                  .watch(gradesProvider)
                  .when(
                    data: (grades) => BaseStatCard(
                      title: 'Notes',
                      value: '${grades.length} enregistrements',
                      icon: Icons.star_rounded,
                      color: const Color(0xFF34D399), // Emerald 400
                      onTap: () {
                        final user = ref.read(authStateProvider).value;
                        final isStudentOrParent =
                            user?.role == 'student' || user?.role == 'parent';

                        if (isStudentOrParent) {
                          // Group grades by class ID
                          final Map<int, List<GradeModel>> classBuckets = {};
                          for (final grade in grades) {
                            if (grade.schoolClassId != null) {
                              classBuckets
                                  .putIfAbsent(grade.schoolClassId!, () => [])
                                  .add(grade);
                            }
                          }

                          if (classBuckets.length == 1) {
                            final classId = classBuckets.keys.first;
                            final classes =
                                ref.read(classesProvider).value ?? [];
                            try {
                              final cls = classes.firstWhere(
                                (c) => c.id == classId,
                              );
                              final className = cls.name is Map
                                  ? (cls.name['fr'] ??
                                        cls.name.values.firstOrNull ??
                                        '')
                                  : cls.name.toString();

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GradeListPage(
                                    classId: cls.id,
                                    className: className,
                                  ),
                                ),
                              );
                              return;
                            } catch (_) {
                              // Class not found in provider, fallback to main list
                            }
                          }
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GradeClassListPage(),
                          ),
                        );
                      },
                    ),
                    error: (_, _) => BaseStatCard(
                      title: 'Notes',
                      value: 'Erreur',
                      icon: Icons.star_rounded,
                      color: const Color(0xFF34D399), // Emerald 400
                      onTap: () {},
                    ),
                    loading: () => BaseStatCard(
                      title: 'Notes',
                      value: '',
                      icon: Icons.star_rounded,
                      color: AppTheme.statsGrades,
                      onTap: () {},
                      child: BaseSkeleton(height: 16, width: 60),
                    ),
                  ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ref
                  .watch(attendancesProvider)
                  .when(
                    data: (attendances) => BaseStatCard(
                      title: 'Présence',
                      value: '${attendances.length} enregistrements',
                      icon: Icons.error_outline,
                      color: const Color(0xFFFB7185), // Rose 400
                      onTap: () {
                        final user = ref.read(authStateProvider).value;
                        final isStudentOrParent =
                            user?.role == 'student' || user?.role == 'parent';

                        if (isStudentOrParent) {
                          // Group attendances by class name
                          final Map<String, List<AttendanceModel>>
                          classBuckets = {};
                          for (final attendance in attendances) {
                            final name = attendance.className is Map
                                ? (attendance.className['fr'] ??
                                      attendance.className.values.firstOrNull ??
                                      '')
                                : attendance.className.toString();
                            if (name.isNotEmpty) {
                              classBuckets
                                  .putIfAbsent(name, () => [])
                                  .add(attendance);
                            }
                          }

                          if (classBuckets.length == 1) {
                            final className = classBuckets.keys.first;
                            final classAttendances = classBuckets[className]!;

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AttendanceListPage(
                                  className: className,
                                  attendances: classAttendances,
                                ),
                              ),
                            );
                            return;
                          }
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AttendanceClassListPage(),
                          ),
                        );
                      },
                    ),
                    error: (_, _) => BaseStatCard(
                      title: 'Présence',
                      value: 'Erreur',
                      icon: Icons.error_outline,
                      color: const Color(0xFFFB7185), // Rose 400
                      onTap: () {},
                    ),
                    loading: () => BaseStatCard(
                      title: 'Présence',
                      value: '',
                      icon: Icons.error_outline,
                      color: AppTheme.statsAttendance,
                      onTap: () {},
                      child: BaseSkeleton(height: 16, width: 60),
                    ),
                  ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ref
                  .watch(examsProvider)
                  .when(
                    data: (exams) => BaseStatCard(
                      title: 'Examens',
                      value: '${exams.length} à venir',
                      icon: Icons.event_note_rounded,
                      color: const Color(0xFF818CF8), // Indigo 400
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ExamClassListPage(),
                        ),
                      ),
                    ),
                    error: (_, _) => BaseStatCard(
                      title: 'Examens',
                      value: 'Erreur',
                      icon: Icons.event_note_rounded,
                      color: const Color(0xFF818CF8), // Indigo 400
                      onTap: () {},
                    ),
                    loading: () => BaseStatCard(
                      title: 'Examens',
                      value: '',
                      icon: Icons.event_note_rounded,
                      color: AppTheme.statsExams,
                      onTap: () {},
                      child: BaseSkeleton(height: 16, width: 60),
                    ),
                  ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: BaseStatCard(
                title: 'Emploi',
                value: 'Hebdomadaire',
                icon: Icons.calendar_month_rounded,
                color: AppTheme.statsSchedule,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TimetableViewPage()),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
