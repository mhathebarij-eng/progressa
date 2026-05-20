import 'package:flutter/material.dart';
import 'package:progressa/data/models/grade_model.dart';
import 'package:progressa/core/widgets/grade/grade_score_badge.dart';

enum GroupBy { subject, student }

class GradeAccordion extends StatefulWidget {
  final String title;
  final List<GradeModel> items;
  final Color color;
  final GroupBy groupBy;

  const GradeAccordion({
    super.key,
    required this.title,
    required this.items,
    required this.color,
    required this.groupBy,
  });

  @override
  State<GradeAccordion> createState() => _GradeAccordionState();
}

class _GradeAccordionState extends State<GradeAccordion>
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
                      widget.groupBy == GroupBy.subject
                          ? Icons.book_rounded
                          : Icons.person_rounded,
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
                          '${widget.items.length} notes',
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
                children: widget.items.map((g) => _buildGradeItem(g)).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradeItem(GradeModel grade) {
    // Mini version of grade card for inside accordion
    final secondaryText = widget.groupBy == GroupBy.subject
        ? (grade.studentName is Map
              ? (grade.studentName['fr'] ??
                    grade.studentName.values.firstOrNull ??
                    '')
              : grade.studentName.toString())
        : (grade.subjectName is Map
              ? (grade.subjectName['fr'] ??
                    grade.subjectName.values.firstOrNull ??
                    '')
              : grade.subjectName.toString());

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
                Text(
                  secondaryText,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${grade.createdAt.day}/${grade.createdAt.month}/${grade.createdAt.year}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
          GradeScoreBadge(score: grade.score, compact: true),
        ],
      ),
    );
  }
}
