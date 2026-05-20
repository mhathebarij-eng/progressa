import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:progressa/data/models/attendance_model.dart';
import 'package:progressa/core/widgets/base/base_status_badge.dart';

enum AttendanceGroupBy { none, student, date }

class AttendanceAccordion extends StatefulWidget {
  final String title;
  final List<AttendanceModel> items;
  final Color color;
  final AttendanceGroupBy groupBy;

  const AttendanceAccordion({
    super.key,
    required this.title,
    required this.items,
    required this.color,
    required this.groupBy,
  });

  @override
  State<AttendanceAccordion> createState() => _AttendanceAccordionState();
}

class _AttendanceAccordionState extends State<AttendanceAccordion>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heightFactor;
  late Animation<double> _iconRotation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _heightFactor = _controller.drive(CurveTween(curve: Curves.easeInOut));
    _iconRotation = _controller.drive(Tween<double>(begin: 0.0, end: 0.5));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.color.withValues(alpha: 0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: _toggle,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      widget.groupBy == AttendanceGroupBy.student
                          ? Icons.person_rounded
                          : Icons.calendar_today_rounded,
                      color: widget.color,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.items.length} enregistrement(s)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RotationTransition(
                    turns: _iconRotation,
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizeTransition(
            sizeFactor: _heightFactor,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: widget.items
                    .map((a) => _buildAttendanceItem(a))
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceItem(AttendanceModel attendance) {
    final secondaryText = widget.groupBy == AttendanceGroupBy.student
        ? (attendance.session is Map
              ? (attendance.session!['fr'] ??
                    attendance.session!.values.firstOrNull ??
                    '')
              : attendance.session.toString())
        : (attendance.studentName is Map
              ? (attendance.studentName['fr'] ??
                    attendance.studentName.values.firstOrNull ??
                    '')
              : attendance.studentName.toString());

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (secondaryText.isNotEmpty)
                  Text(
                    secondaryText,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('dd/MM/yyyy').format(attendance.date),
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
          BaseStatusBadge(status: attendance.status),
        ],
      ),
    );
  }
}
