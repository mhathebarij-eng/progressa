import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/providers/timetable_provider.dart';
import 'package:progressa/data/models/timetable_model.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/core/widgets/timetable/timetable_timeline_card.dart';

class TimetableViewPage extends ConsumerStatefulWidget {
  const TimetableViewPage({super.key});

  @override
  ConsumerState<TimetableViewPage> createState() => _TimetableViewPageState();
}

class _TimetableViewPageState extends ConsumerState<TimetableViewPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _days = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
  ];

  @override
  void initState() {
    super.initState();
    // Set initial tab to today
    final today = DateTime.now().weekday - 1; // 0 = Monday
    final initialIndex = today < 6 ? today : 0;
    _tabController = TabController(
      length: _days.length,
      vsync: this,
      initialIndex: initialIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatDayName(String key) {
    final Map<String, String> days = {
      'monday': 'Lundi',
      'tuesday': 'Mardi',
      'wednesday': 'Mercredi',
      'thursday': 'Jeudi',
      'friday': 'Vendredi',
      'saturday': 'Samedi',
      'sunday': 'Dimanche',
    };
    final text = days[key] ?? key;
    return text.length > 3 ? text.substring(0, 3) : text;
  }

  @override
  Widget build(BuildContext context) {
    final timetableAsync = ref.watch(timetableProvider);
    final user = ref.watch(authStateProvider).value;
    final isStudent = user?.role == 'student';
    final isAdmin = user?.role == 'admin';
    final selectedClassId = ref.watch(selectedTimetableClassIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emploi du temps'),
        actions: [
          if (isAdmin || user?.role == 'teacher')
            IconButton(
              icon: Icon(
                selectedClassId == null
                    ? Icons.filter_list_rounded
                    : Icons.filter_list_off_rounded,
                color: selectedClassId == null
                    ? null
                    : Theme.of(context).primaryColor,
              ),
              onPressed: () => _showClassFilter(context),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          tabs: [
            Tab(text: _formatDayName('monday')),
            Tab(text: _formatDayName('tuesday')),
            Tab(text: _formatDayName('wednesday')),
            Tab(text: _formatDayName('thursday')),
            Tab(text: _formatDayName('friday')),
            Tab(text: _formatDayName('saturday')),
          ],
        ),
      ),
      body: Column(
        children: [
          if ((isAdmin || user?.role == 'teacher') && selectedClassId != null)
            _buildFilterIndicator(),
          Expanded(
            child: timetableAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  return _buildEmptyState();
                }

                // Group by day
                final Map<String, List<TimetableModel>> grouped = {};
                for (var item in items) {
                  grouped
                      .putIfAbsent(item.dayOfWeek.toLowerCase(), () => [])
                      .add(item);
                }

                // Sort each day by start time
                grouped.forEach((key, value) {
                  value.sort((a, b) => a.startTime.compareTo(b.startTime));
                });

                return TabBarView(
                  controller: _tabController,
                  children: _days.map((day) {
                    final dayItems = grouped[day] ?? [];
                    if (dayItems.isEmpty) {
                      return _buildNoClassesForDay(day);
                    }
                    return _buildDaySchedule(dayItems, isStudent);
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text('Erreur: $err', textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterIndicator() {
    final classesAsync = ref.watch(classesProvider);
    final selectedClassId = ref.watch(selectedTimetableClassIdProvider);

    String className = '...';
    if (classesAsync.hasValue) {
      final cls = classesAsync.value!.firstWhere(
        (c) => c.id == selectedClassId,
        orElse: () => classesAsync.value!.first, // Should not happen
      );
      className = cls.name;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Filtrage par: $className',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
          TextButton(
            onPressed: () =>
                ref.read(selectedTimetableClassIdProvider.notifier).state =
                    null,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            ),
            child: Text('Effacer', style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _showClassFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final user = ref.read(authStateProvider).value;
            final isAdmin = user?.role == 'admin';
            final classes = ref.watch(classesProvider).value ?? [];

            final availableClasses = isAdmin ? classes : (user?.classes ?? []);

            if (availableClasses.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Sélectionner une classe',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Center(child: Text('Aucune classe disponible')),
                    const SizedBox(height: 12),
                  ],
                ),
              );
            }

            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Sélectionner une classe',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: availableClasses.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final cls = availableClasses[index];
                        final isSelected =
                            ref.watch(selectedTimetableClassIdProvider) ==
                            cls.id;
                        return ListTile(
                          title: Text(
                            cls.name,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : null,
                            ),
                          ),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: Theme.of(context).primaryColor,
                                )
                              : null,
                          onTap: () {
                            ref
                                .read(selectedTimetableClassIdProvider.notifier)
                                .state = cls
                                .id;
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_today_rounded,
              size: 64,
              color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Aucun emploi du temps disponible',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Votre emploi du temps apparaîtra ici',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(
                  context,
                ).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoClassesForDay(String day) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.weekend_rounded,
              size: 64,
              color: Colors.orange,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Pas de cours le ${_formatFullDay(day)}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Profitez de votre temps libre ! 🎉',
            style: TextStyle(
              color: Theme.of(
                context,
              ).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySchedule(List<TimetableModel> items, bool isStudent) {
    final now = DateTime.now();
    final todayDay = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ][now.weekday - 1];

    int activeIndex = -1;
    final nowMinutes = now.hour * 60 + now.minute;

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.dayOfWeek.toLowerCase() == todayDay) {
        final endParts = item.endTime.split(':');
        final endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);

        if (nowMinutes <= endMinutes) {
          activeIndex = i;
          break;
        }
      }
    }

    final scrollController = ScrollController();

    if (activeIndex != -1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            activeIndex * 140.0, // Rough estimate of card height
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
          );
        }
      });
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isFirst = index == 0;
        final isLast = index == items.length - 1;

        return TimetableTimelineCard(
          item: item,
          isFirst: isFirst,
          isLast: isLast,
          index: index,
          isStudent: isStudent,
        );
      },
    );
  }

  String _formatFullDay(String key) {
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
