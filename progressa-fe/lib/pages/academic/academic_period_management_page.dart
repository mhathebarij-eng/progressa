import 'package:flutter/material.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/academic_period_provider.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:intl/intl.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/academic_year_model.dart';
import 'package:progressa/data/models/academic_term_model.dart';

class AcademicPeriodManagementPage extends ConsumerWidget {
  const AcademicPeriodManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearsAsync = ref.watch(academicYearsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Périodes Académiques')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showYearBottomSheet(context, ref),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: yearsAsync.when(
        data: (years) {
          if (years.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 80,
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Aucune entrée trouvée',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => _showYearBottomSheet(context, ref),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Ajouter'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: years.length,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final year = years[index];
              return _buildYearCard(context, ref, year);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              Text('Erreur: $err'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildYearCard(
    BuildContext context,
    WidgetRef ref,
    AcademicYearModel year,
  ) {
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: year.isCurrent
              ? primaryColor.withValues(alpha: 0.2)
              : Theme.of(context).dividerColor.withValues(alpha: 0.05),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            // Year Header
            InkWell(
              onTap: () => _showYearBottomSheet(context, ref, year: year),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: year.isCurrent
                      ? primaryColor.withValues(alpha: 0.03)
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: (year.isCurrent ? primaryColor : Colors.grey)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.calendar_month_rounded,
                        color: year.isCurrent ? primaryColor : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            year.year,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 19,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${year.terms.length} sessions',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (year.isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.green.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          'ACTIF',
                          style: const TextStyle(
                            color: Colors.green,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      )
                    else
                      IconButton(
                        onPressed: () => _setActiveYear(ref, year.id),
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                          color: Colors.grey,
                        ),
                        tooltip: 'Définir comme actif',
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, indent: 20, endIndent: 20),
            // Terms List
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  ...year.terms.map(
                    (term) => _buildTermItem(context, ref, year, term),
                  ),
                  const SizedBox(height: 8),
                  // Add Term Button (Modern Glassmorphism-style Outlined)
                  InkWell(
                    onTap: () => _showTermBottomSheet(context, ref, year.id),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: primaryColor.withValues(alpha: 0.2),
                          width: 1.5,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Ajouter une session',
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermItem(
    BuildContext context,
    WidgetRef ref,
    AcademicYearModel year,
    AcademicTermModel term,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showTermBottomSheet(context, ref, year.id, term: term),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: term.isCurrent
                  ? Theme.of(context).primaryColor.withValues(alpha: 0.05)
                  : null,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (term.isCurrent)
                            const Padding(
                              padding: EdgeInsets.only(right: 8),
                              child: Icon(
                                Icons.star_rounded,
                                color: Colors.amber,
                                size: 16,
                              ),
                            ),
                          Text(
                            term.name,
                            style: TextStyle(
                              fontWeight: term.isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${DateFormat('MMM d').format(term.startDate)} — ${DateFormat('MMM d, y').format(term.endDate)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!term.isCurrent)
                  IconButton(
                    onPressed: () => _setActiveTerm(ref, term.id),
                    icon: const Icon(
                      Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: Colors.grey,
                    ),
                    tooltip: 'Définir comme actif',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _setActiveYear(WidgetRef ref, int yearId) async {
    final apiClient = ref.read(apiClientProvider);
    await apiClient.dio.put(
      '/academic-years/$yearId',
      data: {'is_current': true},
    );
    ref.invalidate(academicYearsProvider);
    ref.invalidate(activePeriodProvider);
  }

  Future<void> _setActiveTerm(WidgetRef ref, int termId) async {
    final apiClient = ref.read(apiClientProvider);
    await apiClient.dio.put(
      '/academic-terms/$termId',
      data: {'is_current': true},
    );
    ref.invalidate(academicYearsProvider);
    ref.invalidate(activePeriodProvider);
  }

  void _showYearBottomSheet(
    BuildContext context,
    WidgetRef ref, {
    AcademicYearModel? year,
  }) {
    final yearController = TextEditingController(text: year?.year ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 10,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              year == null
                  ? 'Nouvelle Année Académique'
                  : 'Modifier l\'Année Académique',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
            BaseTextField(
              controller: yearController,
              label: 'Nom de l\'année (ex: 2024-2025)',
              hint: '2025-2026',
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () async {
                final apiClient = ref.read(apiClientProvider);
                final data = {'year': yearController.text.trim()};
                if (year == null) {
                  await apiClient.dio.post('/academic-years', data: data);
                } else {
                  await apiClient.dio.put(
                    '/academic-years/${year.id}',
                    data: data,
                  );
                }
                ref.invalidate(academicYearsProvider);
                if (context.mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Enregistrer',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTermBottomSheet(
    BuildContext context,
    WidgetRef ref,
    int yearId, {
    AcademicTermModel? term,
  }) {
    final nameController = TextEditingController(
      text: (term?.name is Map) ? (term!.name['fr'] ?? '') : (term?.name ?? ''),
    );
    DateTime start = term?.startDate ?? DateTime.now();
    DateTime end =
        term?.endDate ?? DateTime.now().add(const Duration(days: 90));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 10,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                term == null ? 'Nouvelle Session' : 'Modifier la Session',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              BaseTextField(
                controller: nameController,
                label: 'Nom de la session (ex: 1er Trimestre)',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Date de début',
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: Text(
                        DateFormat('MMM d, y').format(start),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: start,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) setState(() => start = picked);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Date de fin',
                        style: const TextStyle(fontSize: 13),
                      ),
                      subtitle: Text(
                        DateFormat('MMM d, y').format(end),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: end,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) setState(() => end = picked);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () async {
                  final apiClient = ref.read(apiClientProvider);
                  final data = {
                    'name': nameController.text.trim(),
                    'academic_year_id': yearId,
                    'start_date': DateFormat('yyyy-MM-dd').format(start),
                    'end_date': DateFormat('yyyy-MM-dd').format(end),
                  };
                  if (term == null) {
                    await apiClient.dio.post('/academic-terms', data: data);
                  } else {
                    await apiClient.dio.put(
                      '/academic-terms/${term.id}',
                      data: data,
                    );
                  }
                  ref.invalidate(academicYearsProvider);
                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Enregistrer',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
