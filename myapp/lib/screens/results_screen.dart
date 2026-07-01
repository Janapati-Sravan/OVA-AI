import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/analysis_models.dart';
import '../services/app_state.dart';
import '../services/auth_provider.dart';
import '../services/storage_service.dart';
import '../utils/theme.dart';
import '../widgets/section_card.dart';
import 'blood_report_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  List<AnalysisRecord> history = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      history = StorageService.instance.getAnalyses(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    if (!appState.hasAnalyzed || appState.result == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('No analysis yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Complete the assessment to see results.'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: const Text('Blood Report')), body: const BloodReportScreen())),
                ),
                child: const Text('Start Assessment'),
              ),
              if (history.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Past analyses', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                ...history.take(3).map((h) => Text('${h.diagnosis} - ${h.riskScore.toStringAsFixed(0)}%')),
              ],
            ],
          ),
        ),
      );
    }

    final result = appState.result!;
    final cond = result.conditionResult;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: 'Condition',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cond.primaryDiagnosis, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Severity: ${cond.severity}'),
              const SizedBox(height: 8),
              Text(cond.explanation, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
        SectionCard(
          title: 'Overall Risk',
          trailing: Text('${result.riskScore.toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w700)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(result.riskLevel, style: TextStyle(fontWeight: FontWeight.w700, color: Color(result.riskColor))),
              const SizedBox(height: 6),
              Text(result.recommendation, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        SectionCard(
          title: 'Phenotype',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Type ${result.phenotype.phenotype} - ${result.phenotype.severity}', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(result.phenotype.description, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
        if (result.bloodAnalysis.isNotEmpty)
          SectionCard(
            title: 'Blood Analysis',
            child: Column(
              children: result.bloodAnalysis.map((item) {
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.test, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  subtitle: Text('Normal: ${item.normalRange} ${item.unit}', style: const TextStyle(fontSize: 11)),
                  trailing: Text('${item.value} ${item.unit}\n${item.status}',
                      textAlign: TextAlign.right, style: const TextStyle(fontSize: 11)),
                );
              }).toList(),
            ),
          ),
        SectionCard(
          title: 'Complication Risks',
          child: Column(
            children: [
              _riskRow('Diabetes', result.complicationRisks.diabetesRisk),
              _riskRow('Heart', result.complicationRisks.heartRisk),
              _riskRow('Fertility', result.complicationRisks.fertilityRisk),
              _riskRow('Thyroid', result.complicationRisks.thyroidRisk),
              _riskRow('Mental Health', result.complicationRisks.mentalHealthRisk),
            ],
          ),
        ),
        SectionCard(
          title: 'Recommendations',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionList('Diet', result.recommendations.diet),
              _sectionList('Exercise', result.recommendations.exercise),
              _sectionList('Lifestyle', result.recommendations.lifestyle),
              _sectionList('Medical', result.recommendations.medical),
              _sectionList('Supplements', result.recommendations.supplements),
            ],
          ),
        ),
        SectionCard(
          title: 'Disclaimer',
          child: const Text(
            'This is a screening tool only. Consult a qualified gynecologist for diagnosis and treatment.',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _riskRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: const TextStyle(fontSize: 12))),
          Expanded(
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              color: value >= 60 ? AppColors.danger : (value >= 35 ? AppColors.warning : AppColors.success),
            ),
          ),
          const SizedBox(width: 8),
          Text('${value.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _sectionList(String title, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          ...items.map((item) => Text('- $item', style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}
