import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';
import '../utils/analysis_engine.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';
import 'symptom_screen.dart';

class BloodReportScreen extends StatefulWidget {
  const BloodReportScreen({super.key});

  @override
  State<BloodReportScreen> createState() => _BloodReportScreenState();
}

class _BloodReportScreenState extends State<BloodReportScreen> {
  final Map<String, TextEditingController> _controllers = {};

  final List<Map<String, String>> _fields = const [
    {'key': 'lh', 'label': 'LH', 'unit': 'mIU/mL'},
    {'key': 'fsh', 'label': 'FSH', 'unit': 'mIU/mL'},
    {'key': 'testosterone', 'label': 'Testosterone', 'unit': 'ng/dL'},
    {'key': 'dhea_s', 'label': 'DHEA-S', 'unit': 'ug/dL'},
    {'key': 'amh', 'label': 'AMH', 'unit': 'ng/mL'},
    {'key': 'prolactin', 'label': 'Prolactin', 'unit': 'ng/mL'},
    {'key': 'tsh', 'label': 'TSH', 'unit': 'mIU/L'},
    {'key': 'progesterone', 'label': 'Progesterone', 'unit': 'ng/mL'},
    {'key': 'estradiol', 'label': 'Estradiol (E2)', 'unit': 'pg/mL'},
    {'key': 'cortisol', 'label': 'Cortisol', 'unit': 'ug/dL'},
    {'key': 'fasting_insulin', 'label': 'Fasting Insulin', 'unit': 'uIU/mL'},
    {'key': 'fasting_glucose', 'label': 'Fasting Glucose', 'unit': 'mg/dL'},
    {'key': 'hba1c', 'label': 'HbA1c', 'unit': '%'},
    {'key': 'total_cholesterol', 'label': 'Total Cholesterol', 'unit': 'mg/dL'},
    {'key': 'hdl', 'label': 'HDL', 'unit': 'mg/dL'},
    {'key': 'ldl', 'label': 'LDL', 'unit': 'mg/dL'},
    {'key': 'triglycerides', 'label': 'Triglycerides', 'unit': 'mg/dL'},
    {'key': 'vitamin_d', 'label': 'Vitamin D', 'unit': 'ng/mL'},
  ];

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();
    for (final field in _fields) {
      final key = field['key']!;
      final value = app.bloodValues[key] ?? 0;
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

  void _saveAndNext() {
    final values = <String, double>{};
    for (final field in _fields) {
      final key = field['key']!;
      final raw = _controllers[key]?.text.trim() ?? '';
      final val = double.tryParse(raw) ?? 0;
      if (val > 0) values[key] = val;
    }
    context.read<AppState>().setBloodValues(values);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Symptoms')),
          body: const SymptomScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lh = double.tryParse(_controllers['lh']?.text ?? '') ?? 0;
    final fsh = double.tryParse(_controllers['fsh']?.text ?? '') ?? 0;
    final insulin = double.tryParse(_controllers['fasting_insulin']?.text ?? '') ?? 0;
    final glucose = double.tryParse(_controllers['fasting_glucose']?.text ?? '') ?? 0;
    final ratio = (lh > 0 && fsh > 0) ? (lh / fsh) : 0;
    final homa = (insulin > 0 && glucose > 0) ? AnalysisEngine.calculateHomaIR(insulin, glucose) : 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (ratio > 0 || homa > 0)
          SectionCard(
            title: 'Derived Values',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ratio > 0) Text('LH/FSH ratio: ${ratio.toStringAsFixed(2)}'),
                if (homa > 0) Text('HOMA-IR: ${homa.toStringAsFixed(2)}'),
              ],
            ),
          ),
        ..._fields.map((field) {
          final key = field['key']!;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _controllers[key],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '${field['label']} (${field['unit']})',
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        PrimaryButton(label: 'Next: Symptoms', onPressed: _saveAndNext),
        const SizedBox(height: 12),
        const Text(
          'You may skip blood values and proceed using symptoms only.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}
