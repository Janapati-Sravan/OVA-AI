import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';
import '../services/auth_provider.dart';
import '../widgets/primary_button.dart';
import 'results_screen.dart';

class UltrasoundScreen extends StatefulWidget {
  const UltrasoundScreen({super.key});

  @override
  State<UltrasoundScreen> createState() => _UltrasoundScreenState();
}

class _UltrasoundScreenState extends State<UltrasoundScreen> {
  final Map<String, TextEditingController> _controllers = {};

  final List<Map<String, String>> _fields = const [
    {'key': 'left_ovary_volume', 'label': 'Left ovary volume (mL)'},
    {'key': 'right_ovary_volume', 'label': 'Right ovary volume (mL)'},
    {'key': 'left_follicle_count', 'label': 'Left follicle count'},
    {'key': 'right_follicle_count', 'label': 'Right follicle count'},
    {'key': 'avg_follicle_size', 'label': 'Average follicle size (mm)'},
    {'key': 'endometrial_thickness', 'label': 'Endometrial thickness (mm)'},
  ];

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();
    for (final field in _fields) {
      final key = field['key']!;
      final value = app.ultrasound[key] ?? 0;
      _controllers[key] = TextEditingController(text: value > 0 ? value.toString() : '');
    }
  }

  @override
  void dispose() {
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _analyze({required bool includeValues}) {
    final app = context.read<AppState>();
    if (includeValues) {
      final values = <String, double>{};
      for (final field in _fields) {
        final key = field['key']!;
        final raw = _controllers[key]?.text.trim() ?? '';
        final val = double.tryParse(raw) ?? 0;
        if (val > 0) values[key] = val;
      }
      app.setUltrasound(values);
    }

    final userId = context.read<AuthProvider>().user?.id;
    app.analyze(userId: userId);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Results')),
          body: const ResultsScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ultrasound Data')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Enter ultrasound measurements if available. You can skip this step and still get results.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            ..._fields.map((field) {
              final key = field['key']!;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: _controllers[key],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: field['label']),
                ),
              );
            }),
            const SizedBox(height: 12),
            PrimaryButton(label: 'Analyze with Ultrasound', onPressed: () => _analyze(includeValues: true)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _analyze(includeValues: false),
              child: const Text('Skip Ultrasound and Analyze'),
            ),
          ],
        ),
      ),
    );
  }
}


