import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/selected_child_provider.dart';
import 'package:progressa/pages/artelligence/artelligence_page.dart';

import 'package:progressa/data/providers/alert_provider.dart';
import 'package:progressa/data/providers/announcement_provider.dart';
import 'package:progressa/core/widgets/exam/exam_urgent_alert.dart';
import 'package:progressa/core/widgets/academic/upcoming_session_alert.dart';
import 'package:progressa/core/widgets/announcement/announcement_card.dart';
import 'package:progressa/core/widgets/user/parent_child_selector.dart';
import 'package:progressa/core/widgets/base/base_skeleton.dart';
import 'package:progressa/core/widgets/home/home_header.dart';
import 'package:progressa/core/widgets/home/home_stats_grid.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final selectedChild = ref.watch(selectedChildProvider);
    final upcomingSession = ref.watch(upcomingSessionProvider);
    final urgentExams = ref.watch(urgentExamsProvider);
    final isParent = user?.role == 'parent';

    // Auto-select first child if parent and none (or invalid) selected
    if (isParent && user != null && user.children.isNotEmpty) {
      final isInvalid =
          selectedChild == null ||
          !user.children.any((c) => c.id == selectedChild.id);
      if (isInvalid) {
        Future.microtask(() {
          ref.read(selectedChildProvider.notifier).state = user.children.first;
        });
      }
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ArtelligencePage()),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: Text(
          'Gemini',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(user: user, isParent: isParent),
              // Child Switcher for Parents
              if (isParent) ...[
                const SizedBox(height: 16),
                ParentChildSelector(user: user!, selectedChild: selectedChild),
              ],

              // Upcoming Session Alert (not for admins)
              if (user?.role != 'admin' && upcomingSession != null) ...[
                const SizedBox(height: 24),
                UpcomingSessionAlert(session: upcomingSession),
              ],
              // Urgent Exam Alert (not for admins)
              if (user?.role != 'admin' && urgentExams.isNotEmpty) ...[
                const SizedBox(height: 24),
                ...urgentExams.map(
                  (exam) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ExamUrgentAlert(exam: exam),
                  ),
                ),
              ],

              const SizedBox(height: 32),
              const HomeStatsGrid(),
              const SizedBox(height: 32),
              Text(
                'Annonces récentes',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ref
                  .watch(announcementsProvider)
                  .when(
                    data: (announcements) {
                      if (announcements.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              'Aucune annonce active',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.color,
                              ),
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: announcements.take(3).map((announcement) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AnnouncementCard(
                              title: announcement.title is Map
                                  ? (announcement.title['fr'] ??
                                        announcement.title.values.firstOrNull ??
                                        '')
                                  : announcement.title.toString(),
                              body: announcement.body is Map
                                  ? (announcement.body['fr'] ??
                                        announcement.body.values.firstOrNull ??
                                        '')
                                  : announcement.body.toString(),
                              time: DateFormat.jm().format(
                                announcement.createdAt,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () =>
                        const BaseSkeletonList(itemCount: 3, itemHeight: 120),
                    error: (err, stack) => Center(
                      child: Text(
                        'Erreur lors du chargement des annonces: $err',
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
