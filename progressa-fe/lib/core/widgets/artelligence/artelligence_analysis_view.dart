import 'package:flutter/material.dart';

class ArtelligenceAnalysisView extends StatelessWidget {
  final Map<String, dynamic> analysisData;

  const ArtelligenceAnalysisView({super.key, required this.analysisData});

  @override
  Widget build(BuildContext context) {
    final String summary =
        analysisData['summary'] ?? 'Aucune analyse disponible.';
    final List<dynamic> recommendations = analysisData['recommendations'] ?? [];
    final String riskLevel = (analysisData['risk_level'] ?? 'UNKNOWN')
        .toString()
        .toUpperCase();

    Color riskColor;
    String riskLabel;
    switch (riskLevel) {
      case 'HIGH':
        riskColor = Colors.redAccent;
        riskLabel = 'ÉLEVÉ';
        break;
      case 'MEDIUM':
        riskColor = Colors.orangeAccent;
        riskLabel = 'MOYEN';
        break;
      case 'LOW':
        riskColor = Colors.greenAccent;
        riskLabel = 'FAIBLE';
        break;
      default:
        riskColor = Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;
        riskLabel = 'INCONNU';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCard(
            context,
            'Niveau de risque académique',
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: riskColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: riskColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    riskLabel,
                    style: TextStyle(
                      color: riskColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                if (analysisData['reason'] != null) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      analysisData['reason'],
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildCard(
            context,
            'Résumé des performances',
            child: Text(
              summary,
              style: const TextStyle(height: 1.5, fontSize: 15),
            ),
          ),
          const SizedBox(height: 20),
          _buildCard(
            context,
            'Recommandations personnalisées',
            child: Column(
              children: recommendations
                  .map(
                    (rec) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              rec.toString(),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Rapport exporté en PDF (Simulé)'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
              label: const Text(
                'EXPORTER LE RAPPORT D\'ANALYSE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    String title, {
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
