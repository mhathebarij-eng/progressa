import 'package:flutter/material.dart';
import 'package:progressa/core/theme/app_theme.dart';

class GradeScoreBadge extends StatelessWidget {
  final double score;
  final bool compact;

  const GradeScoreBadge({super.key, required this.score, this.compact = false});

  Color _getGradeColor(BuildContext context, double score) {
    return AppTheme.getScoreColor(score);
  }

  @override
  Widget build(BuildContext context) {
    final color = _getGradeColor(context, score);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(compact ? 8 : 10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            score.toStringAsFixed(1),
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: color,
              fontSize: compact ? 13 : 16,
            ),
          ),
          Text(
            '/20',
            style: TextStyle(
              fontSize: compact ? 9 : 11,
              color: color.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
