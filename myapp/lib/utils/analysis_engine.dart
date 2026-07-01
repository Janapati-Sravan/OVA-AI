import 'dart:math';

import '../models/analysis_models.dart';

class AnalysisEngine {
  // Normal ranges
  static const Map<String, Map<String, dynamic>> _normalRanges = {
    'lh': {'min': 1.0, 'max': 12.0, 'unit': 'mIU/mL', 'label': 'LH', 'relevance': 'PCOS'},
    'fsh': {'min': 1.5, 'max': 12.0, 'unit': 'mIU/mL', 'label': 'FSH', 'relevance': 'PCOD/PCOS'},
    'lh_fsh_ratio': {'min': 0.5, 'max': 2.0, 'unit': 'ratio', 'label': 'LH/FSH Ratio', 'relevance': 'PCOS'},
    'testosterone': {'min': 15.0, 'max': 70.0, 'unit': 'ng/dL', 'label': 'Testosterone', 'relevance': 'PCOS'},
    'dhea_s': {'min': 35.0, 'max': 430.0, 'unit': 'ug/dL', 'label': 'DHEA-S', 'relevance': 'PCOS'},
    'amh': {'min': 1.0, 'max': 4.0, 'unit': 'ng/mL', 'label': 'AMH', 'relevance': 'PCOD/PCOS'},
    'prolactin': {'min': 2.0, 'max': 29.0, 'unit': 'ng/mL', 'label': 'Prolactin', 'relevance': 'PCOD/PCOS'},
    'tsh': {'min': 0.4, 'max': 4.0, 'unit': 'mIU/L', 'label': 'TSH', 'relevance': 'PCOD/PCOS'},
    'progesterone': {'min': 0.1, 'max': 25.0, 'unit': 'ng/mL', 'label': 'Progesterone', 'relevance': 'PCOD'},
    'estradiol': {'min': 30.0, 'max': 400.0, 'unit': 'pg/mL', 'label': 'Estradiol (E2)', 'relevance': 'PCOD'},
    'cortisol': {'min': 6.0, 'max': 23.0, 'unit': 'ug/dL', 'label': 'Cortisol', 'relevance': 'PCOS'},
    'fasting_insulin': {'min': 2.0, 'max': 25.0, 'unit': 'uIU/mL', 'label': 'Fasting Insulin', 'relevance': 'PCOS'},
    'fasting_glucose': {'min': 70.0, 'max': 100.0, 'unit': 'mg/dL', 'label': 'Fasting Glucose', 'relevance': 'PCOS'},
    'hba1c': {'min': 4.0, 'max': 5.7, 'unit': '%', 'label': 'HbA1c', 'relevance': 'PCOS'},
    'homa_ir': {'min': 0.5, 'max': 2.5, 'unit': 'score', 'label': 'HOMA-IR', 'relevance': 'PCOS'},
    'total_cholesterol': {'min': 0.0, 'max': 200.0, 'unit': 'mg/dL', 'label': 'Total Cholesterol', 'relevance': 'PCOD/PCOS'},
    'hdl': {'min': 40.0, 'max': 60.0, 'unit': 'mg/dL', 'label': 'HDL', 'relevance': 'PCOD/PCOS'},
    'ldl': {'min': 0.0, 'max': 130.0, 'unit': 'mg/dL', 'label': 'LDL', 'relevance': 'PCOD/PCOS'},
    'triglycerides': {'min': 0.0, 'max': 150.0, 'unit': 'mg/dL', 'label': 'Triglycerides', 'relevance': 'PCOD/PCOS'},
    'vitamin_d': {'min': 30.0, 'max': 100.0, 'unit': 'ng/mL', 'label': 'Vitamin D', 'relevance': 'PCOD/PCOS'},
  };

  static const Map<String, double> _symptomWeightsPcos = {
    'irregular_periods': 20,
    'weight_gain': 8,
    'excess_hair_growth': 15,
    'severe_acne': 12,
    'acne': 8,
    'hair_loss': 7,
    'dark_skin_patches': 10,
    'difficulty_pregnant': 12,
    'mood_swings': 4,
    'fatigue': 4,
    'pelvic_pain': 5,
    'sleep_problems': 3,
    'heavy_bleeding': 6,
    'fast_food': 3,
    'family_pcos': 14,
    'family_diabetes': 8,
    'deepening_voice': 10,
    'insulin_resistance_signs': 12,
    'anxiety_depression': 5,
  };

  static const Map<String, double> _symptomWeightsPcod = {
    'irregular_periods': 18,
    'weight_gain': 10,
    'excess_hair_growth': 8,
    'acne': 10,
    'hair_loss': 8,
    'dark_skin_patches': 7,
    'difficulty_pregnant': 10,
    'mood_swings': 6,
    'fatigue': 5,
    'pelvic_pain': 8,
    'sleep_problems': 5,
    'heavy_bleeding': 10,
    'fast_food': 4,
    'family_pcos': 12,
    'family_diabetes': 6,
    'bloating': 8,
    'breast_tenderness': 6,
    'mild_weight_gain': 7,
  };

  static double calculateBMI(double weight, double height) {
    if (weight <= 0 || height <= 0) return 0;
    return weight / pow(height / 100.0, 2);
  }

  static double calculateHomaIR(double insulin, double glucose) {
    if (insulin <= 0 || glucose <= 0) return 0;
    return (insulin * glucose) / 405.0;
  }

  static ({List<BloodAnalysisItem> items, int abnormal}) analyzeBloodReport(
    Map<String, double> blood,
  ) {
    final items = <BloodAnalysisItem>[];
    var abnormal = 0;

    final lh = blood['lh'] ?? 0.toDouble();
    final fsh = blood['fsh'] ?? 0.toDouble();
    final lhFshRatio = (lh > 0 && fsh > 0) ? lh / fsh : 0.toDouble();
    final insulin = blood['fasting_insulin'] ?? 0.toDouble();
    final glucose = blood['fasting_glucose'] ?? 0.toDouble();
    final homaIr = (insulin > 0 && glucose > 0) ? calculateHomaIR(insulin, glucose) : 0.toDouble();

    final allValues = <String, double>{
      ...blood,
      if (lhFshRatio > 0) 'lh_fsh_ratio': lhFshRatio,
      if (homaIr > 0) 'homa_ir': homaIr,
    }..removeWhere((key, value) => value <= 0);

    for (final entry in allValues.entries) {
      final range = _normalRanges[entry.key];
      if (range == null) continue;

      var status = 'Normal';
      var statusIcon = 'OK';
      final min = range['min'] as double;
      final max = range['max'] as double;
      if (entry.value < min) {
        status = 'LOW';
        statusIcon = 'DOWN';
        abnormal += 1;
      } else if (entry.value > max) {
        status = 'HIGH';
        statusIcon = 'UP';
        abnormal += 1;
      }

      items.add(BloodAnalysisItem(
        test: range['label'] as String,
        value: double.parse(entry.value.toStringAsFixed(2)),
        unit: range['unit'] as String,
        normalRange: '$min - $max',
        status: status,
        statusIcon: statusIcon,
        relevance: range['relevance'] as String,
      ));
    }

    return (items: items, abnormal: abnormal);
  }

  static ConditionResult classifyCondition({
    required Map<String, double> blood,
    required PersonalInfo personal,
    required Map<String, bool> symptoms,
    required Map<String, double> ultrasound,
  }) {
    var pcosScore = 0.0;
    var pcodScore = 0.0;

    final lh = blood['lh'] ?? 0;
    final fsh = blood['fsh'] ?? 0;
    final lhFsh = (lh > 0 && fsh > 0) ? lh / fsh : 0;

    if ((blood['testosterone'] ?? 0) > 70) pcosScore += 25;
    if ((blood['dhea_s'] ?? 0) > 430) pcosScore += 15;
    if (lhFsh > 2.5) pcosScore += 20;

    final insulin = blood['fasting_insulin'] ?? 0;
    final glucose = blood['fasting_glucose'] ?? 0;
    final homaIr = (insulin > 0 && glucose > 0) ? calculateHomaIR(insulin, glucose) : 0;
    if (homaIr > 2.5) pcosScore += 20;
    if (insulin > 25) pcosScore += 15;
    if ((blood['fasting_glucose'] ?? 0) > 100) pcosScore += 10;
    if ((blood['hba1c'] ?? 0) > 5.7) pcosScore += 10;

    if (symptoms['severe_acne'] == true) pcosScore += 12;
    if (symptoms['deepening_voice'] == true) pcosScore += 15;
    if (symptoms['insulin_resistance_signs'] == true) pcosScore += 15;
    if (symptoms['excess_hair_growth'] == true) pcosScore += 10;
    if (symptoms['anxiety_depression'] == true) pcosScore += 5;

    final bmi = personal.bmi > 0 ? personal.bmi : calculateBMI(personal.weight, personal.height);
    if (bmi > 30) pcosScore += 15;
    if (personal.cycleRegularity == 'absent') pcosScore += 20;
    if (personal.cycleRegularity == 'very_irregular') pcosScore += 12;

    final totalFollicles = (ultrasound['left_follicle_count'] ?? 0) + (ultrasound['right_follicle_count'] ?? 0);
    if (totalFollicles >= 12 && totalFollicles < 20) pcodScore += 20;
    if (totalFollicles >= 20) pcosScore += 20;

    final ovVol = max(ultrasound['left_ovary_volume'] ?? 0, ultrasound['right_ovary_volume'] ?? 0);
    if (ovVol > 10 && ovVol <= 16) pcodScore += 15;
    if (ovVol > 16) pcosScore += 15;

    final estradiol = blood['estradiol'] ?? 0;
    if (estradiol > 0 && estradiol < 30) pcodScore += 10;
    if (lhFsh > 1.5 && lhFsh <= 2.5) pcodScore += 10;
    final amh = blood['amh'] ?? 0;
    if (amh > 4 && amh <= 7) pcodScore += 15;
    if (amh > 7) pcosScore += 15;

    if (symptoms['bloating'] == true) pcodScore += 8;
    if (symptoms['breast_tenderness'] == true) pcodScore += 6;
    if (symptoms['mild_weight_gain'] == true) pcodScore += 7;
    if (symptoms['heavy_bleeding'] == true) pcodScore += 8;

    if (personal.cycleRegularity == 'irregular') pcodScore += 15;
    if (personal.cycleLength > 35 && personal.cycleLength <= 45) pcodScore += 10;

    if (symptoms['irregular_periods'] == true) { pcodScore += 10; pcosScore += 10; }
    if (symptoms['weight_gain'] == true) { pcodScore += 5; pcosScore += 5; }
    if (symptoms['acne'] == true) { pcodScore += 7; pcosScore += 5; }
    if (symptoms['hair_loss'] == true) { pcodScore += 6; pcosScore += 5; }
    if (symptoms['dark_skin_patches'] == true) { pcodScore += 5; pcosScore += 8; }
    if (symptoms['family_pcos'] == true) { pcodScore += 8; pcosScore += 12; }
    if (symptoms['pelvic_pain'] == true) pcodScore += 8;
    if (symptoms['fatigue'] == true) { pcodScore += 4; pcosScore += 4; }

    const maxPcod = 150.0;
    const maxPcos = 200.0;
    final pcodPct = min(((pcodScore / maxPcod) * 100).round(), 100);
    final pcosPct = min(((pcosScore / maxPcos) * 100).round(), 100);

    const threshold = 30;
    final hasPcod = pcodPct >= threshold;
    final hasPcos = pcosPct >= threshold;

    String condition;
    String primaryDiagnosis;
    String explanation;
    String severity;

    if (hasPcos && hasPcod) {
      condition = 'Both';
      primaryDiagnosis = 'PCOS with PCOD features';
      explanation = 'Signs suggest both PCOD and PCOS. PCOS is the more severe hormonal-metabolic condition. PCOD features suggest follicular imbalance.';
      severity = pcosPct >= 65 ? 'Severe' : 'Moderate';
    } else if (hasPcos) {
      condition = 'PCOS';
      primaryDiagnosis = 'PCOS (Polycystic Ovary Syndrome)';
      explanation = 'Findings suggest PCOS - a hormonal and metabolic disorder. Key markers include elevated androgens, insulin resistance, and/or severe cycle irregularity.';
      severity = pcosPct >= 65 ? 'Severe' : pcosPct >= 45 ? 'Moderate' : 'Mild';
    } else if (hasPcod) {
      condition = 'PCOD';
      primaryDiagnosis = 'PCOD (Polycystic Ovarian Disease)';
      explanation = 'Findings suggest PCOD. It is milder than PCOS and often responds to lifestyle changes.';
      severity = pcodPct >= 65 ? 'Moderate' : 'Mild';
    } else {
      condition = 'None';
      primaryDiagnosis = 'No PCOD/PCOS Detected';
      explanation = 'Current data does not meet thresholds for PCOD or PCOS. Continue healthy habits and monitor symptoms.';
      severity = 'Not Detected';
    }

    return ConditionResult(
      condition: condition,
      pcodScore: pcodPct,
      pcosScore: pcosPct,
      primaryDiagnosis: primaryDiagnosis,
      explanation: explanation,
      severity: severity,
    );
  }

  static PhenotypeResult classifyPhenotype({
    required Map<String, double> blood,
    required Map<String, bool> symptoms,
    required Map<String, double> ultrasound,
  }) {
    final hyperandrogenism = (blood['testosterone'] ?? 0) > 70 ||
        symptoms['excess_hair_growth'] == true ||
        symptoms['severe_acne'] == true ||
        symptoms['acne'] == true;

    final ovulatoryDysfunction = symptoms['irregular_periods'] == true ||
        ((blood['progesterone'] ?? 0) > 0 && (blood['progesterone'] ?? 0) < 3);

    final totalFollicles = (ultrasound['left_follicle_count'] ?? 0) + (ultrasound['right_follicle_count'] ?? 0);
    final polycysticOvaries = totalFollicles >= 12 ||
        (ultrasound['left_ovary_volume'] ?? 0) > 10 ||
        (ultrasound['right_ovary_volume'] ?? 0) > 10;

    final lh = blood['lh'] ?? 0;
    final fsh = blood['fsh'] ?? 0;
    final lhFsh = (lh > 0 && fsh > 0) ? lh / fsh : 0;
    final insulin = blood['fasting_insulin'] ?? 0;
    final glucose = blood['fasting_glucose'] ?? 0;
    final homaIr = (insulin > 0 && glucose > 0) ? calculateHomaIR(insulin, glucose) : 0;
    final hasMetabolics = homaIr > 2.5 || lhFsh > 2 || (blood['testosterone'] ?? 0) > 70;
    final inferredCondition = hasMetabolics ? 'PCOS' : polycysticOvaries ? 'PCOD' : 'None';

    if (hyperandrogenism && ovulatoryDysfunction && polycysticOvaries) {
      return PhenotypeResult(
        phenotype: 'A',
        severity: 'Most Severe',
        description: 'All three Rotterdam criteria present.',
        hyperandrogenism: true,
        ovulatoryDysfunction: true,
        polycysticOvaries: true,
        condition: 'PCOS',
      );
    }
    if (hyperandrogenism && ovulatoryDysfunction) {
      return PhenotypeResult(
        phenotype: 'B',
        severity: 'Severe',
        description: 'Hyperandrogenism with anovulation, no polycystic ovaries on scan.',
        hyperandrogenism: true,
        ovulatoryDysfunction: true,
        polycysticOvaries: false,
        condition: 'PCOS',
      );
    }
    if (hyperandrogenism && polycysticOvaries) {
      return PhenotypeResult(
        phenotype: 'C',
        severity: 'Moderate',
        description: 'Hyperandrogenism with polycystic ovaries and regular cycles.',
        hyperandrogenism: true,
        ovulatoryDysfunction: false,
        polycysticOvaries: true,
        condition: inferredCondition,
      );
    }
    if (ovulatoryDysfunction && polycysticOvaries) {
      return PhenotypeResult(
        phenotype: 'D',
        severity: 'Mild',
        description: 'Anovulation with polycystic ovaries without elevated androgens.',
        hyperandrogenism: false,
        ovulatoryDysfunction: true,
        polycysticOvaries: true,
        condition: 'PCOD',
      );
    }

    return PhenotypeResult(
      phenotype: 'None',
      severity: 'No PCOD/PCOS',
      description: 'Does not meet Rotterdam criteria.',
      hyperandrogenism: hyperandrogenism,
      ovulatoryDysfunction: ovulatoryDysfunction,
      polycysticOvaries: polycysticOvaries,
      condition: 'None',
    );
  }

  static ComplicationRisks calculateComplicationRisks({
    required Map<String, double> blood,
    required PersonalInfo personal,
    required Map<String, bool> symptoms,
  }) {
    final insulin = blood['fasting_insulin'] ?? 0;
    final glucose = blood['fasting_glucose'] ?? 0;
    final homaIr = (insulin > 0 && glucose > 0) ? calculateHomaIR(insulin, glucose) : 0;
    final bmi = personal.bmi;

    var diabetes = 0.0;
    if (homaIr > 2.5) diabetes += 30;
    if ((blood['fasting_glucose'] ?? 0) > 100) diabetes += 25;
    if (bmi > 30) diabetes += 20;
    if (symptoms['family_diabetes'] == true) diabetes += 15;
    if ((blood['hba1c'] ?? 0) > 5.7) diabetes += 10;

    var heart = 0.0;
    if ((blood['total_cholesterol'] ?? 0) > 200) heart += 25;
    if ((blood['ldl'] ?? 0) > 130) heart += 25;
    if ((blood['hdl'] ?? 999) > 0 && (blood['hdl'] ?? 999) < 40) heart += 20;
    if ((blood['triglycerides'] ?? 0) > 150) heart += 20;
    if (bmi > 30) heart += 10;

    var fertility = 0.0;
    if (symptoms['irregular_periods'] == true) fertility += 30;
    if ((blood['amh'] ?? 0) > 4.0) fertility += 25;
    final lh = blood['lh'] ?? 0;
    final fsh = blood['fsh'] ?? 0;
    final lhFsh = (lh > 0 && fsh > 0) ? lh / fsh : 0;
    if (lhFsh > 2) fertility += 20;
    if (personal.age > 35) fertility += 15;
    if (bmi > 30) fertility += 10;

    var thyroid = 0.0;
    if ((blood['tsh'] ?? 0) > 4.0) thyroid += 40;
    if ((blood['tsh'] ?? 0) > 0 && (blood['tsh'] ?? 0) < 0.4) thyroid += 35;
    if (symptoms['fatigue'] == true) thyroid += 15;
    if (symptoms['weight_gain'] == true) thyroid += 10;

    var mental = 0.0;
    if (symptoms['anxiety_depression'] == true) mental += 35;
    if (symptoms['mood_swings'] == true) mental += 20;
    if (symptoms['sleep_problems'] == true) mental += 15;
    if (symptoms['fatigue'] == true) mental += 10;
    if ((blood['cortisol'] ?? 0) > 23) mental += 20;

    return ComplicationRisks(
      diabetesRisk: min(diabetes, 100),
      heartRisk: min(heart, 100),
      fertilityRisk: min(fertility, 100),
      thyroidRisk: min(thyroid, 100),
      mentalHealthRisk: min(mental, 100),
    );
  }

  static double calculateOverallRisk({
    required Map<String, double> blood,
    required PersonalInfo personal,
    required Map<String, bool> symptoms,
    required Map<String, double> ultrasound,
  }) {
    var score = 0.0;

    var symptomScore = 0.0;
    _symptomWeightsPcos.forEach((key, weight) {
      if (symptoms[key] == true) symptomScore += weight;
    });
    score += min(symptomScore, 100) * 0.4;

    var bloodScore = 0.0;
    final lh = blood['lh'] ?? 0;
    final fsh = blood['fsh'] ?? 0;
    final lhFsh = (lh > 0 && fsh > 0) ? lh / fsh : 0;
    if (lhFsh > 2) bloodScore += 20;
    if ((blood['testosterone'] ?? 0) > 70) bloodScore += 20;
    if ((blood['amh'] ?? 0) > 4.0) bloodScore += 15;
    if ((blood['fasting_insulin'] ?? 0) > 25) bloodScore += 15;
    final insulin = blood['fasting_insulin'] ?? 0;
    final glucose = blood['fasting_glucose'] ?? 0;
    final homaIr = (insulin > 0 && glucose > 0) ? calculateHomaIR(insulin, glucose) : 0;
    if (homaIr > 2.5) bloodScore += 15;
    if ((blood['vitamin_d'] ?? 999) < 20 && (blood['vitamin_d'] ?? 0) > 0) bloodScore += 5;
    if ((blood['tsh'] ?? 0) > 4.0) bloodScore += 5;
    if ((blood['dhea_s'] ?? 0) > 430) bloodScore += 5;

    final hasAnyBlood = blood.values.any((v) => v > 0);
    if (hasAnyBlood) score += min(bloodScore, 100) * 0.35;

    final totalFollicles = (ultrasound['left_follicle_count'] ?? 0) + (ultrasound['right_follicle_count'] ?? 0);
    var usScore = 0.0;
    if (totalFollicles >= 12) usScore += 50;
    if ((ultrasound['left_ovary_volume'] ?? 0) > 10 || (ultrasound['right_ovary_volume'] ?? 0) > 10) usScore += 30;
    final avgFollicle = ultrasound['avg_follicle_size'] ?? 0;
    if (avgFollicle > 0 && avgFollicle < 9) usScore += 20;

    final hasAnyUs = ultrasound.values.any((v) => v > 0);
    if (hasAnyUs) score += min(usScore, 100) * 0.15;

    var personalScore = 0.0;
    final bmi = personal.bmi;
    if (bmi > 30) personalScore += 40;
    if (bmi > 25 && bmi <= 30) personalScore += 20;
    if (personal.cycleRegularity == 'very_irregular' || personal.cycleRegularity == 'absent') personalScore += 40;
    if (personal.cycleRegularity == 'irregular') personalScore += 25;
    if (personal.cycleLength > 35) personalScore += 20;

    score += min(personalScore, 100) * 0.1;

    return double.parse(score.toStringAsFixed(1));
  }

  static ({String level, int color}) getRiskLevel(double score) {
    if (score >= 75) return (level: 'HIGH RISK', color: 0xFFEF4444);
    if (score >= 55) return (level: 'MODERATE-HIGH RISK', color: 0xFFF97316);
    if (score >= 35) return (level: 'MODERATE RISK', color: 0xFFF59E0B);
    if (score >= 15) return (level: 'LOW-MODERATE RISK', color: 0xFF10B981);
    return (level: 'LOW RISK', color: 0xFF22C55E);
  }

  static Recommendations getRecommendations(double riskScore, ConditionResult condition) {
    final recs = Recommendations(
      diet: [
        'Follow a low-GI, anti-inflammatory diet',
        'Reduce sugar and refined carbs',
        'Include healthy fats (avocado, nuts, olive oil)',
        'Eat omega-3 rich foods (salmon, flaxseeds)',
        'Eat high-fiber vegetables daily',
        'Include lean proteins (lentils, tofu, eggs)',
        'Avoid processed foods',
        'Drink 8-10 glasses of water daily',
      ],
      exercise: [
        '30 min moderate-intensity cardio daily',
        'Yoga for hormonal balance',
        'Strength training 3x/week',
        'Walk daily (8-10k steps)',
        'Swimming or cycling as low-impact options',
        'Short meditation for stress reduction',
      ],
      lifestyle: [
        'Maintain 7-8 hours of sleep',
        'Practice daily stress reduction',
        'Avoid screens before bed',
        'Stop smoking',
        'Limit alcohol',
        'Track periods and symptoms monthly',
        'Get regular sunlight for Vitamin D',
      ],
      medical: [],
      supplements: [
        'Vitamin D3 if deficient',
        'Omega-3 fatty acids',
        'Inositol (Myo + D-chiro, 40:1)',
        'Folic Acid',
        'Zinc and Magnesium',
        'Chromium (insulin sensitivity)',
        'N-Acetyl Cysteine (NAC)',
      ],
      pcodSpecific: [
        'PCOD responds well to lifestyle changes',
        'Focus on estrogen-balancing foods',
        'Daily walking helps regulate cycles',
      ],
      pcosSpecific: [
        'PCOS requires medical supervision',
        'Metformin may be prescribed for insulin resistance',
        'Hormonal therapy may be used for cycle regulation',
        'Regular metabolic monitoring is recommended',
      ],
    );

    if (riskScore > 60) {
      recs.medical.addAll([
        'Visit a gynecologist as soon as possible',
        'Get a complete hormonal panel',
        'Schedule a pelvic ultrasound',
        'Assess insulin resistance',
        'Follow up every 3 months',
      ]);
    } else if (riskScore > 30) {
      recs.medical.addAll([
        'Schedule a gynecologist consultation within 1 month',
        'Get basic hormonal blood work',
        'Pelvic ultrasound recommended',
        'Follow up in 6 months',
      ]);
    } else {
      recs.medical.addAll([
        'Annual health check-up recommended',
        'Monitor new or worsening symptoms',
        'Keep tracking your cycle',
      ]);
    }

    return recs;
  }

  static AnalysisResult runFullAnalysis({
    required Map<String, double> blood,
    required PersonalInfo personal,
    required Map<String, bool> symptoms,
    required Map<String, double> ultrasound,
  }) {
    final riskScore = calculateOverallRisk(
      blood: blood,
      personal: personal,
      symptoms: symptoms,
      ultrasound: ultrasound,
    );
    final riskLevel = getRiskLevel(riskScore);
    final analysis = analyzeBloodReport(blood);
    final phenotype = classifyPhenotype(blood: blood, symptoms: symptoms, ultrasound: ultrasound);
    final condition = classifyCondition(blood: blood, personal: personal, symptoms: symptoms, ultrasound: ultrasound);
    final risks = calculateComplicationRisks(blood: blood, personal: personal, symptoms: symptoms);
    final recommendations = getRecommendations(riskScore, condition);

    String recommendation;
    if (riskScore >= 75) {
      recommendation = 'Immediate doctor consultation recommended';
    } else if (riskScore >= 55) {
      recommendation = 'Schedule a doctor visit soon';
    } else if (riskScore >= 35) {
      recommendation = 'Monitor symptoms closely';
    } else if (riskScore >= 15) {
      recommendation = 'Maintain a healthy lifestyle';
    } else {
      recommendation = 'Continue healthy habits';
    }

    final diagnosis = riskScore >= 50
        ? '${condition.condition != 'None' ? condition.condition : 'PCOD/PCOS'} Suspected'
        : 'No PCOD/PCOS Detected';

    return AnalysisResult(
      diagnosis: diagnosis,
      riskScore: riskScore,
      riskLevel: riskLevel.level,
      riskColor: riskLevel.color,
      recommendation: recommendation,
      conditionResult: condition,
      bloodAnalysis: analysis.items,
      abnormalCount: analysis.abnormal,
      phenotype: phenotype,
      complicationRisks: risks,
      recommendations: recommendations,
    );
  }

  static Map<String, double> defaultBloodValues() => {
    'lh': 0,
    'fsh': 0,
    'testosterone': 0,
    'dhea_s': 0,
    'amh': 0,
    'prolactin': 0,
    'tsh': 0,
    'progesterone': 0,
    'estradiol': 0,
    'cortisol': 0,
    'fasting_insulin': 0,
    'fasting_glucose': 0,
    'hba1c': 0,
    'total_cholesterol': 0,
    'hdl': 0,
    'ldl': 0,
    'triglycerides': 0,
    'vitamin_d': 0,
  };

  static Map<String, double> defaultUltrasoundValues() => {
    'left_ovary_volume': 0,
    'right_ovary_volume': 0,
    'left_follicle_count': 0,
    'right_follicle_count': 0,
    'avg_follicle_size': 0,
    'endometrial_thickness': 0,
  };

  static Map<String, bool> defaultSymptoms() {
    final keys = <String>{
      ..._symptomWeightsPcos.keys,
      ..._symptomWeightsPcod.keys,
    };
    return {for (final k in keys) k: false};
  }
}
