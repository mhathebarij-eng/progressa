import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:progressa/data/providers/exam_provider.dart';
import 'package:progressa/pages/exam/exam_entry_page.dart';
import 'package:progressa/data/providers/auth_provider.dart';

class ExamManagementPage extends ConsumerWidget {
  const ExamManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examsAsync = ref.watch(examsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des examens')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ExamEntryPage()),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: examsAsync.when(
        data: (exams) => ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: exams.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final exam = exams[index];
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.08),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ExamEntryPage(exam: exam)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              exam.title.isEmpty ? 'Examen' : exam.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          PopupMenuButton(
                            icon: Icon(
                              Icons.more_vert,
                              size: 20,
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall?.color,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: const Text('Modifier'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  'Supprimer',
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                            onSelected: (val) async {
                              if (val == 'edit') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ExamEntryPage(exam: exam),
                                  ),
                                );
                              } else if (val == 'delete') {
                                final apiClient = ref.read(apiClientProvider);
                                try {
                                  await apiClient.dio.delete(
                                    '/exams/${exam.id}',
                                  );
                                  ref.invalidate(examsProvider);
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Erreur: $e')),
                                    );
                                  }
                                }
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${exam.subjectName} · ${exam.className}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildChip(
                            context,
                            Icons.calendar_today_rounded,
                            (() {
                              try {
                                return DateFormat(
                                  'dd MMM yyyy',
                                  'fr',
                                ).format(DateTime.parse(exam.date));
                              } catch (_) {
                                return exam.date;
                              }
                            })(),
                          ),
                          _buildChip(
                            context,
                            Icons.access_time_rounded,
                            (() {
                              String s = exam.startTime.length > 5
                                  ? exam.startTime.substring(0, 5)
                                  : exam.startTime;
                              String e = exam.endTime.length > 5
                                  ? exam.endTime.substring(0, 5)
                                  : exam.endTime;
                              return '$s - $e';
                            })(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _buildChip(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Theme.of(context).primaryColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
