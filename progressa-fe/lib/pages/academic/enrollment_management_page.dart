import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/academic_year_model.dart';
import 'package:progressa/core/utils/name_parser.dart';
import 'package:progressa/data/providers/academic_period_provider.dart';
import 'package:progressa/data/models/school_class_model.dart'; // Kept from original, not in instruction's partial list

final enrollmentsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.dio.get(
    '/users',
    queryParameters: {'role': 'student'},
  );

  if (response.statusCode == 200) {
    // Need to fetch each student's classes or use a dedicated enrollments endpoint if it existed
    // For now, let's assume we fetch all students and we can manage their classes
    return (response.data as List)
        .map((json) => Map<String, dynamic>.from(json))
        .toList();
  }
  return [];
});

class EnrollmentManagementPage extends ConsumerWidget {
  const EnrollmentManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(enrollmentsProvider);
    final classesAsync = ref.watch(classesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des inscriptions')),
      body: studentsAsync.when(
        data: (students) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            // Assuming the backend returns 'classes' with the student
            final List<dynamic> enrolledClasses = student['classes'] ?? [];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                title: Text(
                  NameParser.parse(student),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  enrolledClasses.isEmpty
                      ? 'Inscrit dans aucune classe'
                      : 'Inscrit en: ${enrolledClasses.map((c) => c['name']).join(', ')}',
                ),
                trailing: IconButton(
                  icon: Icon(
                    Icons.edit_note,
                    color: Theme.of(context).primaryColor,
                  ),
                  onPressed: () => _showEnrollmentBottomSheet(
                    context,
                    ref,
                    student,
                    classesAsync.asData?.value ?? [],
                  ),
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
      ),
    );
  }

  void _showEnrollmentBottomSheet(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> student,
    List<SchoolClassModel> classes,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final studentName = NameParser.parse(student);
        final studentClasses = (student['classes'] as List?) ?? [];

        // Find the initial selected class ID
        int? initialSelectedClassId;
        if (studentClasses.isNotEmpty) {
          final firstEnrolledId = studentClasses.first['id'];
          if (classes.any((c) => c.id == firstEnrolledId)) {
            initialSelectedClassId = firstEnrolledId;
          }
        }

        int? selectedClassId = initialSelectedClassId;
        bool isProcessing = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                top: 12,
                left: 24,
                right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag Handle
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Header
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Theme.of(
                          context,
                        ).primaryColor.withValues(alpha: 0.1),
                        child: Icon(
                          Icons.person_rounded,
                          color: Theme.of(context).primaryColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Inscrire un élève',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              studentName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Class Selection Dropdown
                  DropdownButtonFormField<int>(
                    initialValue: selectedClassId,
                    decoration: InputDecoration(
                      labelText: 'Sélectionner une classe',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.school_rounded),
                    ),
                    items: [
                      DropdownMenuItem<int>(
                        value: null,
                        child: const Text('Aucun'),
                      ),
                      ...classes.map((cls) {
                        return DropdownMenuItem<int>(
                          value: cls.id,
                          child: Text(cls.name),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedClassId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 32),
                  // Action Button
                  ElevatedButton(
                    onPressed: isProcessing
                        ? null
                        : () async {
                            setState(() {
                              isProcessing = true;
                            });
                            final apiClient = ref.read(apiClientProvider);
                            try {
                              if (selectedClassId != null) {
                                final activePeriod = await ref.read(
                                  activePeriodProvider.future,
                                );
                                final academicYearId =
                                    (activePeriod['year'] as AcademicYearModel?)
                                        ?.id;

                                await apiClient.dio.post(
                                  '/enrollments',
                                  data: {
                                    'student_id': student['id'],
                                    'school_class_id': selectedClassId,
                                    'academic_year_id': academicYearId,
                                  },
                                );
                              } else {
                                // Unenroll from all classes
                                for (final ec in studentClasses) {
                                  await apiClient.dio.delete(
                                    '/enrollments',
                                    data: {
                                      'student_id': student['id'],
                                      'school_class_id': ec['id'],
                                    },
                                  );
                                }
                              }
                              ref.invalidate(enrollmentsProvider);
                              if (context.mounted) Navigator.pop(context);
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Erreur lors de la mise à jour de l\'inscription: $e',
                                    ),
                                  ),
                                );
                              }
                            } finally {
                              if (context.mounted) {
                                setState(() {
                                  isProcessing = false;
                                });
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isProcessing
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Enregistrer',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
