import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/timetable_model.dart';
import 'package:progressa/pages/timetable/timetable_entry_page.dart';
import 'package:progressa/pages/timetable/timetable_class_list_page.dart';

final allTimetablesProvider = FutureProvider<List<TimetableModel>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.dio.get('/timetables');
  if (response.statusCode == 200) {
    return (response.data as List)
        .map((j) => TimetableModel.fromJson(Map<String, dynamic>.from(j)))
        .toList();
  }
  return [];
});

/// Grouping provider that processes data once per update
final timetableGroupsProvider = Provider<Map<String, List<TimetableModel>>>((
  ref,
) {
  final timetables = ref.watch(allTimetablesProvider).value ?? [];
  final Map<String, List<TimetableModel>> groups = {};

  for (var t in timetables) {
    final className = t.className;
    groups.putIfAbsent(className, () => []).add(t);
  }

  return groups;
});

/// Sorted class names provider
final sortedTimetableClassesProvider = Provider<List<String>>((ref) {
  final groups = ref.watch(timetableGroupsProvider);
  return groups.keys.toList()..sort();
});

class TimetableManagementPage extends ConsumerWidget {
  const TimetableManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timetablesAsync = ref.watch(allTimetablesProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Gérer les emplois du temps'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TimetableEntryPage()),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Ajouter',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: timetablesAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_busy_rounded,
                    size: 80,
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune entrée trouvée.',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            );
          }

          final sortedClasses = ref.watch(sortedTimetableClassesProvider);
          final groups = ref.watch(timetableGroupsProvider);

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            physics: const BouncingScrollPhysics(),
            itemCount: sortedClasses.length,
            itemBuilder: (context, index) {
              final className = sortedClasses[index];
              final sessions = groups[className] ?? [];
              final accentColor = Theme.of(context).primaryColor;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            TimetableClassListPage(className: className),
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
                                      '${sessions.length} séances',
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
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Theme.of(context).textTheme.bodySmall?.color,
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
    );
  }
}
