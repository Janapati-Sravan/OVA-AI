import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/analysis_models.dart';
import '../services/app_state.dart';
import '../services/auth_provider.dart';
import '../services/storage_service.dart';
import '../utils/helpers.dart';
import '../utils/theme.dart';
import '../widgets/section_card.dart';
import 'blood_report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<AnalysisRecord> history = [];
  List<PeriodLog> periods = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      history = StorageService.instance.getAnalyses(user.id);
      periods = StorageService.instance.getPeriods(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final appState = context.watch<AppState>();
    final last = history.isNotEmpty ? history.first : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome back, ${user?.name.split(' ').first ?? 'User'}',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                const Text(
                  'AI-powered PCOD and PCOS screening with personalized insights.',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: const Text('Blood Report')), body: const BloodReportScreen())),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(appState.hasAnalyzed ? 'New Assessment' : 'Start Assessment'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (last != null)
            SectionCard(
              title: 'Latest Health Score',
              trailing: Text('${last.riskScore.toStringAsFixed(0)}%',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(last.riskLevel, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text('Diagnosis: ${last.diagnosis}', style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  Text('Last assessed: ${formatShortDate(DateTime.parse(last.date))}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                ],
              ),
            )
          else
            SectionCard(
              title: ' ASSESSMENT',
              child: const Text('Complete your assessment to see your health score.'),
            ),
          SectionCard(
            title: 'Daily Tip',
            child: const Text('Maintain consistent sleep and daily movement to support hormone balance.'),
          ),
          if (periods.isNotEmpty)
            SectionCard(
              title: 'Period Tracker',
              child: Text('Last period: ${formatShortDate(DateTime.parse(periods.first.startDate))}'),
            )
          else
            SectionCard(
              title: 'Period Tracker',
              child: const Text('No periods logged yet.'),
            ),
          SectionCard(
            title: 'Medical Disclaimer',
            child: const Text(
              'Ova AI is a screening tool only. Consult a qualified gynecologist for diagnosis and treatment.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
