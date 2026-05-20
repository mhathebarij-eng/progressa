import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/models/user_model.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/pages/user/user_entry_page.dart';

final usersProvider = FutureProvider.family<List<UserModel>, String>((
  ref,
  role,
) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.dio.get(
    '/users',
    queryParameters: {'role': role},
  );

  if (response.statusCode == 200) {
    return (response.data as List)
        .map((json) => UserModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }
  return [];
});

class UserManagementPage extends ConsumerWidget {
  final String role; // 'teacher', 'student', or 'parent'

  const UserManagementPage({super.key, required this.role});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = role == 'teacher'
        ? 'Enseignants'
        : role == 'student'
        ? 'Élèves'
        : 'Parents';
    final usersAsync = ref.watch(usersProvider(role));

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: usersAsync.when(
        data: (users) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).primaryColor.withValues(alpha: 0.1),
                  child: Text(
                    (user.name is Map
                                ? (user.name['fr'] ??
                                      user.name.values.firstOrNull ??
                                      '')
                                : user.name.toString())
                            .isNotEmpty
                        ? (user.name is Map
                              ? (user.name['fr'] ??
                                    user.name.values.firstOrNull ??
                                    '')
                              : user.name.toString())[0]
                        : '?',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  user.name is Map
                      ? (user.name['fr'] ?? user.name.values.firstOrNull ?? '')
                      : user.name.toString(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(user.email),
                trailing: PopupMenuButton(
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
                  onSelected: (value) async {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UserEntryPage(user: user, defaultRole: role),
                        ),
                      );
                    } else if (value == 'delete') {
                      final apiClient = ref.read(apiClientProvider);
                      try {
                        await apiClient.dio.delete('/users/${user.id}');
                        ref.invalidate(usersProvider(role));
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Erreur lors de la suppression: $e',
                              ),
                            ),
                          );
                        }
                      }
                    }
                  },
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => UserEntryPage(defaultRole: role)),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
