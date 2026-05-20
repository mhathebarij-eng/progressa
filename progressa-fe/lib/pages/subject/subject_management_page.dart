import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/pages/subject/subject_entry_page.dart';

class SubjectManagementPage extends ConsumerWidget {
  const SubjectManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(subjectsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gérer les matières')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SubjectEntryPage()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: subjectsAsync.when(
        data: (subjects) => ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: subjects.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final sub = subjects[index];
            return ListTile(
              tileColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Icon(Icons.book, color: Theme.of(context).primaryColor),
              title: Text(
                sub.name is Map
                    ? (sub.name['fr'] ?? sub.name.values.firstOrNull ?? '')
                    : sub.name.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(sub.code ?? 'Pas de code'),
              trailing: PopupMenuButton(
                icon: Icon(
                  Icons.more_vert,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'edit', child: const Text('Modifier')),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Supprimer',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
                onSelected: (val) async {
                  if (val == 'edit') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SubjectEntryPage(
                          subject: {
                            'id': sub.id,
                            'name': sub.name,
                            'code': sub.code,
                          },
                        ),
                      ),
                    );
                  } else if (val == 'delete') {
                    final apiClient = ref.read(apiClientProvider);
                    try {
                      await apiClient.dio.delete('/subjects/${sub.id}');
                      ref.invalidate(subjectsProvider);
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
                      }
                    }
                  }
                },
              ),
              onTap: () {},
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Erreur: $e')),
      ),
    );
  }
}
