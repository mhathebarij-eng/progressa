import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/pages/class/class_management_page.dart';
import 'package:progressa/pages/subject/subject_management_page.dart';
import 'package:progressa/pages/user/user_management_page.dart';
import 'package:progressa/pages/academic/enrollment_management_page.dart';
import 'package:progressa/pages/timetable/timetable_management_page.dart';
import 'package:progressa/pages/exam/exam_management_page.dart';
import 'package:progressa/pages/academic/academic_period_management_page.dart';
import 'package:progressa/pages/announcement/announcement_management_page.dart';

class ManagementPage extends ConsumerWidget {
  const ManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion Administration')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildManagementSection(context, 'Structure de l\'école', [
            _buildManagementCard(context, 'Classes', Icons.meeting_room, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ClassManagementPage()),
              );
            }),
            _buildManagementCard(context, 'Matières', Icons.book, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SubjectManagementPage(),
                ),
              );
            }),
            _buildManagementCard(
              context,
              'Examens',
              Icons.assignment_turned_in,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ExamManagementPage()),
                );
              },
            ),
          ]),
          const SizedBox(height: 32),
          _buildManagementSection(context, 'Utilisateurs', [
            _buildManagementCard(context, 'Enseignants', Icons.face, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const UserManagementPage(role: 'teacher'),
                ),
              );
            }),
            _buildManagementCard(context, 'Élèves', Icons.person, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const UserManagementPage(role: 'student'),
                ),
              );
            }),
            _buildManagementCard(context, 'Parents', Icons.family_restroom, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const UserManagementPage(role: 'parent'),
                ),
              );
            }),
          ]),
          const SizedBox(height: 32),
          _buildManagementSection(context, 'Académique', [
            _buildManagementCard(
              context,
              'Inscriptions',
              Icons.app_registration,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EnrollmentManagementPage(),
                  ),
                );
              },
            ),
            _buildManagementCard(
              context,
              'Emplois du temps',
              Icons.calendar_month,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TimetableManagementPage(),
                  ),
                );
              },
            ),
            _buildManagementCard(
              context,
              'Gérer les annonces',
              Icons.campaign_outlined,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AnnouncementManagementPage(),
                  ),
                );
              },
            ),
            _buildManagementCard(
              context,
              'Périodes académiques',
              Icons.date_range,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AcademicPeriodManagementPage(),
                  ),
                );
              },
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildManagementSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.5,
          children: children,
        ),
      ],
    );
  }

  Widget _buildManagementCard(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Theme.of(context).primaryColor, size: 32),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
