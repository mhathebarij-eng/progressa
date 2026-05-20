import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:progressa/data/providers/exam_provider.dart';
import 'package:progressa/data/models/exam_model.dart';
import 'package:progressa/core/widgets/base/base_skeleton.dart';
import 'package:progressa/core/widgets/exam/exam_card.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/auth_provider.dart';

class ExamClassListPage extends ConsumerStatefulWidget {
  const ExamClassListPage({super.key});

  @override
  ConsumerState<ExamClassListPage> createState() => _ExamClassListPageState();
}

class _ExamClassListPageState extends ConsumerState<ExamClassListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final examsAsync = ref.watch(examsProvider);
    final user = ref.watch(authStateProvider).value;
    final isAdmin = user?.role == 'admin';
    final selectedClassId = ref.watch(selectedExamClassIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Examens'),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (isAdmin)
            IconButton(
              icon: Icon(
                selectedClassId == null
                    ? Icons.filter_list_rounded
                    : Icons.filter_list_off_rounded,
                color: selectedClassId == null
                    ? null
                    : Theme.of(context).primaryColor,
              ),
              onPressed: () => _showClassFilter(context, ref),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          tabs: [
            Tab(text: 'À venir'),
            Tab(text: 'Passés'),
          ],
        ),
      ),
      body: Column(
        children: [
          if (isAdmin && selectedClassId != null)
            _buildFilterIndicator(context, ref),
          Expanded(
            child: examsAsync.when(
              data: (exams) {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);

                final upcomingExams = exams.where((e) {
                  final date = DateTime.parse(e.date);
                  return !date.isBefore(today);
                }).toList();

                final pastExams = exams.where((e) {
                  final date = DateTime.parse(e.date);
                  return date.isBefore(today);
                }).toList();

                // Sort upcoming ASC, past DESC
                upcomingExams.sort((a, b) => a.date.compareTo(b.date));
                pastExams.sort((a, b) => b.date.compareTo(a.date));

                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildExamList(context, upcomingExams),
                    _buildExamList(context, pastExams),
                  ],
                );
              },
              loading: () => ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                itemCount: 5,
                itemBuilder: (context, index) =>
                    const BaseSkeletonCard(height: 160),
              ),
              error: (err, stack) => Center(child: Text('Erreur: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamList(BuildContext context, List<ExamModel> exams) {
    if (exams.isEmpty) {
      return _buildEmptyState(context);
    }

    // Group exams by month
    final groupedExams = groupBy(exams, (ExamModel e) {
      final date = DateTime.parse(e.date);
      return DateFormat('MMMM yyyy', 'fr').format(date);
    });

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      itemCount: groupedExams.length,
      itemBuilder: (context, index) {
        final month = groupedExams.keys.elementAt(index);
        final monthExams = groupedExams[month]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthHeader(context, month),
            ...monthExams.map((exam) => ExamCard(exam: exam)),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildFilterIndicator(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(classesProvider);
    final selectedClassId = ref.watch(selectedExamClassIdProvider);

    String className = '...';
    if (classesAsync.hasValue) {
      final cls = classesAsync.value!.firstWhereOrNull(
        (c) => c.id == selectedClassId,
      );
      if (cls != null) {
        className = cls.name is Map
            ? (cls.name['fr'] ?? cls.name.values.firstOrNull ?? '')
            : cls.name.toString();
      }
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
              'Filtrage par : $className',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
          TextButton(
            onPressed: () =>
                ref.read(selectedExamClassIdProvider.notifier).state = null,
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

  void _showClassFilter(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final classesAsync = ref.watch(classesProvider);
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
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  classesAsync.when(
                    data: (classes) => Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: classes.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final cls = classes[index];
                          final isSelected =
                              ref.watch(selectedExamClassIdProvider) == cls.id;
                          return ListTile(
                            title: Text(
                              cls.name is Map
                                  ? (cls.name['fr'] ??
                                        cls.name.values.firstOrNull ??
                                        '')
                                  : cls.name.toString(),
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
                                  .read(selectedExamClassIdProvider.notifier)
                                  .state = cls
                                  .id;
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) =>
                        Center(child: const Text('Erreur de chargement')),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMonthHeader(BuildContext context, String month) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 16, top: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              month.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).primaryColor,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Divider(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_note_rounded,
            size: 80,
            color: Theme.of(
              context,
            ).textTheme.bodyMedium?.color?.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun examen trouvé',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Veuillez revenir plus tard.',
            style: TextStyle(
              color: Theme.of(
                context,
              ).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
