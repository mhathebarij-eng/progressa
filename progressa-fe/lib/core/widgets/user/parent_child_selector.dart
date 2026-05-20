import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/user_model.dart';
import 'package:progressa/data/models/child_model.dart';
import 'package:progressa/data/providers/selected_child_provider.dart';

class ParentChildSelector extends ConsumerWidget {
  final UserModel user;
  final ChildModel? selectedChild;

  const ParentChildSelector({
    super.key,
    required this.user,
    required this.selectedChild,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (user.children.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: user.children.any((c) => c.id == selectedChild?.id)
              ? selectedChild?.id
              : null,
          isExpanded: true,
          icon: Icon(Icons.swap_horiz, color: Theme.of(context).primaryColor),
          hint: const Text('Sélectionner un enfant'),
          items: user.children.map((child) {
            return DropdownMenuItem<int>(
              value: child.id,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    child: const Icon(
                      Icons.child_care,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    child.name is Map
                        ? (child.name['fr'] ??
                              child.name.values.firstOrNull ??
                              '')
                        : child.name.toString(),
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (id) {
            final child = user.children.firstWhere((c) => c.id == id);
            ref.read(selectedChildProvider.notifier).state = child;
          },
        ),
      ),
    );
  }
}
