import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/pages/user/user_management_page.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/core/widgets/base/base_dropdown.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';
import 'package:progressa/core/utils/validators.dart';

class StudentFieldsSection extends ConsumerWidget {
  final TextEditingController studentUniqueIdController;
  final TextEditingController birthDateController;
  final DateTime? birthDate;
  final ValueChanged<DateTime?> onBirthDateChanged;
  final int? selectedClassId;
  final int? selectedParentId;
  final ValueChanged<int?> onClassChanged;
  final ValueChanged<int?> onParentChanged;

  const StudentFieldsSection({
    super.key,
    required this.studentUniqueIdController,
    required this.birthDateController,
    required this.birthDate,
    required this.onBirthDateChanged,
    required this.selectedClassId,
    required this.selectedParentId,
    required this.onClassChanged,
    required this.onParentChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const SizedBox(height: 16),
        BaseTextField(
          label: 'Identifiant unique de l’élève (12 chiffres)',
          controller: studentUniqueIdController,
          prefixIcon: Icons.fingerprint,
          keyboardType: TextInputType.number,
          maxLength: 12,
          validator: Validators.studentId,
        ),
        const SizedBox(height: 16),
        BaseTextField(
          label: 'Date de naissance',
          prefixIcon: Icons.cake_outlined,
          readOnly: true,
          controller: birthDateController,
          validator: (_) =>
              birthDate == null ? 'Date de naissance est requise' : null,
          onTap: () async {
            final now = DateTime.now();
            final picked = await showDatePicker(
              context: context,
              initialDate: birthDate ?? DateTime(now.year - 10, now.month, now.day),
              firstDate: DateTime(1950),
              lastDate: now,
            );
            if (picked != null) {
              onBirthDateChanged(picked);
            }
          },
        ),
        const SizedBox(height: 16),
        ref
            .watch(classesProvider)
            .when(
              data: (classes) => BaseDropdown<int>(
                value: selectedClassId,
                label: 'Sélectionner une classe',
                items: classes
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          c.name is Map
                              ? (c.name['fr'] ??
                                    c.name.values.firstOrNull ??
                                    '')
                              : c.name.toString(),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: onClassChanged,
                validator: (v) => v == null ? 'Sélectionner une classe' : null,
              ),
              loading: () => const BaseDropdown<int>(
                items: [],
                onChanged: null, // Disable while loading
                label: 'Sélectionner une classe',
              ),
              error: (_, _) => const Text('Erreur de chargement'),
            ),
        const SizedBox(height: 16),
        ref
            .watch(usersProvider('parent'))
            .when(
              data: (parents) => BaseDropdown<int?>(
                value: selectedParentId,
                label: 'Compte familial',
                prefixIcon: Icons.family_restroom,
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Aucun / Pas de lien'),
                  ),
                  ...parents.map(
                    (p) => DropdownMenuItem(
                      value: p.id,
                      child: Text(
                        p.name is Map
                            ? (p.name['fr'] ?? p.name.values.firstOrNull ?? '')
                            : p.name.toString(),
                      ),
                    ),
                  ),
                ],
                onChanged: onParentChanged,
              ),
              loading: () => const BaseDropdown<int?>(
                items: [],
                onChanged: null, // Disable while loading
                label: 'Compte familial',
                prefixIcon: Icons.family_restroom,
              ),
              error: (_, _) => const Text('Erreur de chargement'),
            ),
      ],
    );
  }
}
