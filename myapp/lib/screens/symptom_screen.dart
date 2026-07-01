import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/analysis_models.dart';
import '../services/app_state.dart';
import '../utils/analysis_engine.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_card.dart';
import 'ultrasound_screen.dart';

class SymptomScreen extends StatefulWidget {
  const SymptomScreen({super.key});

  @override
  State<SymptomScreen> createState() => _SymptomScreenState();
}

class _SymptomScreenState extends State<SymptomScreen> {
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _waistCtrl = TextEditingController();
  final _cycleCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();

  String cycleRegularity = 'regular';
  late Map<String, bool> symptomMap;

  final List<Map<String, String>> sharedSymptoms = const [
    {'key': 'irregular_periods', 'label': 'Irregular or absent periods'},
    {'key': 'weight_gain', 'label': 'Unexplained weight gain'},
    {'key': 'excess_hair_growth', 'label': 'Excess hair growth'},
    {'key': 'acne', 'label': 'Persistent acne'},
    {'key': 'hair_loss', 'label': 'Hair thinning'},
    {'key': 'dark_skin_patches', 'label': 'Dark skin patches'},
    {'key': 'difficulty_pregnant', 'label': 'Difficulty conceiving'},
    {'key': 'mood_swings', 'label': 'Mood swings or anxiety'},
    {'key': 'fatigue', 'label': 'Chronic fatigue'},
    {'key': 'pelvic_pain', 'label': 'Pelvic pain'},
    {'key': 'sleep_problems', 'label': 'Sleep disturbances'},
    {'key': 'heavy_bleeding', 'label': 'Heavy bleeding'},
    {'key': 'fast_food', 'label': 'High junk food intake'},
    {'key': 'family_pcos', 'label': 'Family history of PCOD/PCOS'},
    {'key': 'family_diabetes', 'label': 'Family history of diabetes'},
  ];

  final List<Map<String, String>> pcodSymptoms = const [
    {'key': 'bloating', 'label': 'Bloating or abdominal discomfort'},
    {'key': 'breast_tenderness', 'label': 'Breast tenderness'},
    {'key': 'mild_weight_gain', 'label': 'Mild weight gain with normal BMI'},
  ];

  final List<Map<String, String>> pcosSymptoms = const [
    {'key': 'severe_acne', 'label': 'Severe or cystic acne'},
    {'key': 'deepening_voice', 'label': 'Voice deepening'},
    {'key': 'insulin_resistance_signs', 'label': 'Sugar cravings or insulin resistance signs'},
    {'key': 'anxiety_depression', 'label': 'Diagnosed anxiety or depression'},
  ];

  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();
    _ageCtrl.text = app.personalInfo.age > 0 ? app.personalInfo.age.toStringAsFixed(0) : '';
    _weightCtrl.text = app.personalInfo.weight > 0 ? app.personalInfo.weight.toStringAsFixed(1) : '';
    _heightCtrl.text = app.personalInfo.height > 0 ? app.personalInfo.height.toStringAsFixed(1) : '';
    _waistCtrl.text = app.personalInfo.waist > 0 ? app.personalInfo.waist.toStringAsFixed(1) : '';
    _cycleCtrl.text = app.personalInfo.cycleLength > 0 ? app.personalInfo.cycleLength.toStringAsFixed(0) : '';
    _durationCtrl.text = app.personalInfo.periodDuration > 0 ? app.personalInfo.periodDuration.toStringAsFixed(0) : '';
    cycleRegularity = app.personalInfo.cycleRegularity;
    symptomMap = Map<String, bool>.from(app.symptoms);
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _waistCtrl.dispose();
    _cycleCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  void _saveAndNext() {
    final weight = double.tryParse(_weightCtrl.text) ?? 0;
    final height = double.tryParse(_heightCtrl.text) ?? 0;
    final bmi = AnalysisEngine.calculateBMI(weight, height);

    final info = PersonalInfo(
      age: double.tryParse(_ageCtrl.text) ?? 0,
      weight: weight,
      height: height,
      waist: double.tryParse(_waistCtrl.text) ?? 0,
      cycleLength: double.tryParse(_cycleCtrl.text) ?? 0,
      periodDuration: double.tryParse(_durationCtrl.text) ?? 0,
      cycleRegularity: cycleRegularity,
      bmi: double.parse(bmi.toStringAsFixed(1)),
    );

    final app = context.read<AppState>();
    app.setPersonalInfo(info);
    app.setSymptoms(symptomMap);

    Navigator.push(context, MaterialPageRoute(builder: (_) => const UltrasoundScreen()));
  }

  Widget _buildSymptomList(String title, List<Map<String, String>> list) {
    return SectionCard(
      title: title,
      child: Column(
        children: list.map((item) {
          final key = item['key']!;
          return CheckboxListTile(
            value: symptomMap[key] ?? false,
            title: Text(item['label']!, style: const TextStyle(fontSize: 13)),
            onChanged: (val) => setState(() => symptomMap[key] = val ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: EdgeInsets.zero,
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weight = double.tryParse(_weightCtrl.text) ?? 0;
    final height = double.tryParse(_heightCtrl.text) ?? 0;
    final bmi = AnalysisEngine.calculateBMI(weight, height);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          title: 'Personal Information',
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ageCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _waistCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Waist (cm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _weightCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Weight (kg)'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _heightCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Height (cm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cycleCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Cycle length (days)'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _durationCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Period duration (days)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Cycle regularity', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700])),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: ['regular', 'irregular', 'very_irregular', 'absent'].map((value) {
                  final selected = cycleRegularity == value;
                  return ChoiceChip(
                    label: Text(value.replaceAll('_', ' ')),
                    selected: selected,
                    onSelected: (_) => setState(() => cycleRegularity = value),
                  );
                }).toList(),
              ),
              if (bmi > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text('BMI: ${bmi.toStringAsFixed(1)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
            ],
          ),
        ),
        _buildSymptomList('Common Symptoms', sharedSymptoms),
        _buildSymptomList('PCOD-Specific Symptoms', pcodSymptoms),
        _buildSymptomList('PCOS-Specific Symptoms', pcosSymptoms),
        const SizedBox(height: 8),
        PrimaryButton(label: 'Next: Ultrasound', onPressed: _saveAndNext),
      ],
    );
  }
}
