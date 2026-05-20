import 'package:flutter/material.dart';
import 'package:progressa/data/models/user_model.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';

class SearchableStudentSelector extends StatefulWidget {
  final List<UserModel> students;
  final List<int> selectedIds;
  final Function(int) onToggle;
  final String? label;

  const SearchableStudentSelector({
    super.key,
    required this.students,
    required this.selectedIds,
    required this.onToggle,
    this.label,
  });

  @override
  State<SearchableStudentSelector> createState() =>
      _SearchableStudentSelectorState();
}

class _SearchableStudentSelectorState extends State<SearchableStudentSelector> {
  late TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleStudent(int id) {
    widget.onToggle(id);
  }

  @override
  Widget build(BuildContext context) {
    final filteredStudents = widget.students.where((student) {
      final name =
          (student.name is Map
                  ? (student.name['fr'] ??
                        student.name.values.firstOrNull ??
                        '')
                  : student.name.toString())
              .toLowerCase();
      final email = student.email.toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || email.contains(query);
    }).toList();

    final selectedCount = widget.selectedIds.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search bar
        BaseTextField(
          controller: _searchController,
          label: widget.label ?? 'Rechercher des élèves',
          prefixIcon: Icons.search,
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
        ),
        const SizedBox(height: 8),

        // Selected count
        if (selectedCount > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '$selectedCount élèves sélectionnés',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

        // Student list
        if (filteredStudents.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Aucun élève trouvé',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filteredStudents.length,
              itemBuilder: (context, index) {
                final student = filteredStudents[index];
                final isSelected = widget.selectedIds.contains(student.id);

                return CheckboxListTile(
                  title: Text(
                    student.name is Map
                        ? (student.name['fr'] ??
                              student.name.values.firstOrNull ??
                              '')
                        : student.name.toString(),
                  ),
                  subtitle: Text(student.email),
                  value: isSelected,
                  onChanged: (_) => _toggleStudent(student.id),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                );
              },
            ),
          ),
      ],
    );
  }
}
