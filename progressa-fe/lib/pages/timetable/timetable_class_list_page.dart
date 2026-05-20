import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/theme/app_theme.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/timetable_model.dart';
import 'package:progressa/pages/timetable/timetable_management_page.dart';
import 'package:progressa/pages/timetable/timetable_entry_page.dart';

class TimetableClassListPage extends ConsumerWidget {
  final String className;

  const TimetableClassListPage({super.key, required this.className});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch sessions for this class
    final classSessions = ref.watch(
      timetableGroupsProvider.select((groups) => groups[className] ?? []),
    );

    // Grouping logic
    final Map<String, List<TimetableModel>> byDay = {};
    for (var s in classSessions) {
      byDay.putIfAbsent(s.dayOfWeek, () => []).add(s);
    }

    // Sort days
    const daysOrder = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    final sortedDays = byDay.keys.toList()
      ..sort(
        (a, b) => daysOrder
            .indexOf(a.toLowerCase())
            .compareTo(daysOrder.indexOf(b.toLowerCase())),
      );

    return Scaffold(
      appBar: AppBar(title: Text(className)),
      body: classSessions.isEmpty
          ? const Center(child: Text('Aucune séance trouvée'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedDays.length,
              itemBuilder: (context, index) {
                final day = sortedDays[index];
                final sessions = byDay[day]!
                  ..sort((a, b) => a.startTime.compareTo(b.startTime));

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        _getDayName(day.toLowerCase()),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          letterSpacing: 1.2,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                    ...sessions.map(
                      (s) => _SessionCard(
                        session: s,
                        color: Theme.of(context).primaryColor,
                        onRefresh: () => ref.invalidate(allTimetablesProvider),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
    );
  }

  String _getDayName(String key) {
    final Map<String, String> days = {
      'monday': 'Lundi',
      'tuesday': 'Mardi',
      'wednesday': 'Mercredi',
      'thursday': 'Jeudi',
      'friday': 'Vendredi',
      'saturday': 'Samedi',
      'sunday': 'Dimanche',
    };
    return days[key.toLowerCase()] ?? key;
  }
}

class _SessionCard extends ConsumerWidget {
  final TimetableModel session;
  final Color color;
  final VoidCallback onRefresh;

  const _SessionCard({
    required this.session,
    required this.color,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TimetableEntryPage(timetable: session),
            ),
          ),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.subjectName is Map
                            ? (session.subjectName['fr'] ??
                                  session.subjectName.values.firstOrNull ??
                                  '')
                            : session.subjectName.toString(),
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
                                Icons.access_time_rounded,
                                size: 14,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.color,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${session.startTime} - ${session.endTime}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.color,
                                ),
                              ),
                            ],
                          ),
                          if (session.room != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.room_rounded,
                                  size: 14,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.color,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  session.room is Map
                                      ? (session.room!['fr'] ??
                                            session.room!.values.firstOrNull ??
                                            '')
                                      : session.room.toString(),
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
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppTheme.danger,
                  ),
                  onPressed: () async {
                    final proceed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Confirmer'),
                        content: const Text(
                          'Voulez-vous vraiment supprimer cette entrée ?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text(
                              'Supprimer',
                              style: TextStyle(color: AppTheme.danger),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (proceed == true) {
                      final apiClient = ref.read(apiClientProvider);
                      try {
                        await apiClient.dio.delete('/timetables/${session.id}');
                        onRefresh();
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
