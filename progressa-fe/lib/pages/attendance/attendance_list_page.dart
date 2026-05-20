import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/attendance_model.dart';
import 'package:progressa/core/widgets/attendance/attendance_accordion.dart';
import 'package:progressa/pages/attendance/attendance_entry_page.dart';
import 'package:progressa/data/providers/auth_provider.dart';

class AttendanceListPage extends ConsumerStatefulWidget {
  final String className;
  final List<AttendanceModel> attendances;

  const AttendanceListPage({
    super.key,
    required this.className,
    required this.attendances,
  });

  @override
  ConsumerState<AttendanceListPage> createState() => _AttendanceListPageState();
}

class _AttendanceListPageState extends ConsumerState<AttendanceListPage> {
  AttendanceGroupBy _groupBy = AttendanceGroupBy.date;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final isStudentOrParent = user?.role == 'student' || user?.role == 'parent';

    final sorted = widget.attendances.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(title: Text(widget.className)),
      floatingActionButton: user?.role == 'teacher'
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AttendanceEntryPage()),
              ),
              backgroundColor: Theme.of(context).primaryColor,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Saisir la présence',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
      body: Column(
        children: [
          // Group-by toggle
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.08),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<AttendanceGroupBy>(
                  segments: [
                    ButtonSegment(
                      value: AttendanceGroupBy.date,
                      label: const Text('Date'),
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    ),
                    if (!isStudentOrParent)
                      ButtonSegment(
                        value: AttendanceGroupBy.student,
                        label: const Text('Élève'),
                        icon: const Icon(
                          Icons.face_retouching_natural,
                          size: 18,
                        ),
                      ),
                  ],
                  selected: {_groupBy},
                  onSelectionChanged: (v) => setState(() => _groupBy = v.first),
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    selectedBackgroundColor: Theme.of(context).primaryColor,
                    selectedForegroundColor: Colors.white,
                    foregroundColor: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.color,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: sorted.isEmpty
                ? _buildEmptyState()
                : _buildGroupedList(sorted),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy_rounded,
            size: 64,
            color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun enregistrement',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedList(List<AttendanceModel> attendances) {
    final Map<String, List<AttendanceModel>> groups = {};
    for (final attendance in attendances) {
      final key = _groupBy == AttendanceGroupBy.student
          ? attendance.studentName
          : '${attendance.date.day.toString().padLeft(2, '0')}/${attendance.date.month.toString().padLeft(2, '0')}/${attendance.date.year}';
      groups.putIfAbsent(key, () => []).add(attendance);
    }

    final keys = groups.keys.toList();
    if (_groupBy == AttendanceGroupBy.date) {
      // Sort by actual date, most recent first
      keys.sort((a, b) {
        final partsA = a.split('/');
        final partsB = b.split('/');
        final dateA = DateTime(
          int.parse(partsA[2]),
          int.parse(partsA[1]),
          int.parse(partsA[0]),
        );
        final dateB = DateTime(
          int.parse(partsB[2]),
          int.parse(partsB[1]),
          int.parse(partsB[0]),
        );
        return dateB.compareTo(dateA);
      });
    } else {
      keys.sort((a, b) => a.compareTo(b));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: keys.length,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final key = keys[index];
        final items = groups[key]!;
        return AttendanceAccordion(
          title: key,
          items: items,
          groupBy: _groupBy,
          color: Theme.of(context).primaryColor,
        );
      },
    );
  }
}
