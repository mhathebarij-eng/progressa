import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/pages/user/user_management_page.dart';
import 'package:progressa/core/widgets/user/searchable_student_selector.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';

class ParentFieldsSection extends ConsumerWidget {
  final TextEditingController fatherNameController;
  final TextEditingController motherNameController;
  final TextEditingController fatherCinController;
  final TextEditingController motherCinController;
  final Set<int> selectedChildIds;
  final Function(Set<int>) onChildrenChanged;

  const ParentFieldsSection({
    super.key,
    required this.fatherNameController,
    required this.motherNameController,
    required this.fatherCinController,
    required this.motherCinController,
    required this.selectedChildIds,
    required this.onChildrenChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const SizedBox(height: 16),
        BaseTextField(controller: fatherNameController, label: 'Nom du père'),
        const SizedBox(height: 16),
        BaseTextField(
          controller: motherNameController,
          label: 'Nom de la mère',
        ),
        const SizedBox(height: 16),
        BaseTextField(
          label: 'CIN du père',
          controller: fatherCinController,
          prefixIcon: Icons.badge,
        ),
        const SizedBox(height: 16),
        BaseTextField(
          label: 'CIN de la mère',
          controller: motherCinController,
          prefixIcon: Icons.badge,
        ),
        const SizedBox(height: 16),
        ref
            .watch(usersProvider('student'))
            .when(
              data: (students) => SearchableStudentSelector(
                students: students,
                selectedIds: selectedChildIds.toList(),
                label: 'Enfants associés',
                onToggle: (id) {
                  final newSet = Set<int>.from(selectedChildIds);
                  if (newSet.contains(id)) {
                    newSet.remove(id);
                  } else {
                    newSet.add(id);
                  }
                  onChildrenChanged(newSet);
                },
              ),
              loading: () => SearchableStudentSelector(
                students: const [],
                selectedIds: const [],
                label: 'Enfants associés',
                onToggle: (_) {},
              ),
              error: (_, _) => const Text('Erreur de chargement'),
            ),
      ],
    );
  }
}
