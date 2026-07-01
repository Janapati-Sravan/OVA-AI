class PersonalInfo {
  PersonalInfo({
    this.age = 0,
    this.weight = 0,
    this.height = 0,
    this.waist = 0,
    this.bmi = 0,
    this.cycleLength = 0,
    this.periodDuration = 0,
    this.cycleRegularity = 'regular',
  });

  double age;
  double weight;
  double height;
  double waist;
  double bmi;
  double cycleLength;
  double periodDuration;
  String cycleRegularity;

  Map<String, dynamic> toJson() => {
    'age': age,
    'weight': weight,
    'height': height,
    'waist': waist,
    'bmi': bmi,
    'cycleLength': cycleLength,
    'periodDuration': periodDuration,
    'cycleRegularity': cycleRegularity,
  };

  static PersonalInfo fromJson(Map<String, dynamic> json) {
    return PersonalInfo(
      age: _toDouble(json['age']),
      weight: _toDouble(json['weight']),
      height: _toDouble(json['height']),
      waist: _toDouble(json['waist']),
      bmi: _toDouble(json['bmi']),
      cycleLength: _toDouble(json['cycleLength']),
      periodDuration: _toDouble(json['periodDuration']),
      cycleRegularity: json['cycleRegularity'] as String? ?? 'regular',
    );
  }

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? 0;
  }
}

class BloodAnalysisItem {
  BloodAnalysisItem({
    required this.test,
    required this.value,
    required this.unit,
    required this.normalRange,
    required this.status,
    required this.statusIcon,
    this.relevance,
  });

  final String test;
  final double value;
  final String unit;
  final String normalRange;
  final String status;
  final String statusIcon;
  final String? relevance;
}

class PhenotypeResult {
  PhenotypeResult({
    required this.phenotype,
    required this.severity,
    required this.description,
    required this.hyperandrogenism,
    required this.ovulatoryDysfunction,
    required this.polycysticOvaries,
    required this.condition,
  });

  final String phenotype;
  final String severity;
  final String description;
  final bool hyperandrogenism;
  final bool ovulatoryDysfunction;
  final bool polycysticOvaries;
  final String condition;
}

class ComplicationRisks {
  ComplicationRisks({
    required this.diabetesRisk,
    required this.heartRisk,
    required this.fertilityRisk,
    required this.thyroidRisk,
    required this.mentalHealthRisk,
  });

  final double diabetesRisk;
  final double heartRisk;
  final double fertilityRisk;
  final double thyroidRisk;
  final double mentalHealthRisk;
}

class Recommendations {
  Recommendations({
    required this.diet,
    required this.exercise,
    required this.lifestyle,
    required this.medical,
    required this.supplements,
    this.pcodSpecific,
    this.pcosSpecific,
  });

  final List<String> diet;
  final List<String> exercise;
  final List<String> lifestyle;
  final List<String> medical;
  final List<String> supplements;
  final List<String>? pcodSpecific;
  final List<String>? pcosSpecific;
}

class ConditionResult {
  ConditionResult({
    required this.condition,
    required this.pcodScore,
    required this.pcosScore,
    required this.primaryDiagnosis,
    required this.explanation,
    required this.severity,
  });

  final String condition;
  final int pcodScore;
  final int pcosScore;
  final String primaryDiagnosis;
  final String explanation;
  final String severity;
}

class AnalysisResult {
  AnalysisResult({
    required this.diagnosis,
    required this.riskScore,
    required this.riskLevel,
    required this.riskColor,
    required this.recommendation,
    required this.conditionResult,
    required this.bloodAnalysis,
    required this.abnormalCount,
    required this.phenotype,
    required this.complicationRisks,
    required this.recommendations,
  });

  final String diagnosis;
  final double riskScore;
  final String riskLevel;
  final int riskColor;
  final String recommendation;
  final ConditionResult conditionResult;
  final List<BloodAnalysisItem> bloodAnalysis;
  final int abnormalCount;
  final PhenotypeResult phenotype;
  final ComplicationRisks complicationRisks;
  final Recommendations recommendations;
}

class AnalysisRecord {
  AnalysisRecord({
    required this.id,
    required this.userId,
    required this.date,
    required this.riskScore,
    required this.riskLevel,
    required this.diagnosis,
    required this.phenotype,
    required this.bloodValues,
    required this.symptoms,
    required this.recommendations,
  });

  final String id;
  final String userId;
  final String date;
  final double riskScore;
  final String riskLevel;
  final String diagnosis;
  final String phenotype;
  final Map<String, double> bloodValues;
  final Map<String, bool> symptoms;
  final Map<String, List<String>> recommendations;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'date': date,
    'riskScore': riskScore,
    'riskLevel': riskLevel,
    'diagnosis': diagnosis,
    'phenotype': phenotype,
    'bloodValues': bloodValues,
    'symptoms': symptoms,
    'recommendations': recommendations,
  };

  static AnalysisRecord fromJson(Map<String, dynamic> json) {
    return AnalysisRecord(
      id: json['id'] as String,
      userId: json['userId'] as String,
      date: json['date'] as String,
      riskScore: _toDouble(json['riskScore']),
      riskLevel: json['riskLevel'] as String? ?? '',
      diagnosis: json['diagnosis'] as String? ?? '',
      phenotype: json['phenotype'] as String? ?? '',
      bloodValues: _toDoubleMap(json['bloodValues']),
      symptoms: _toBoolMap(json['symptoms']),
      recommendations: _toStringListMap(json['recommendations']),
    );
  }

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? 0;
  }

  static Map<String, double> _toDoubleMap(dynamic v) {
    if (v is Map<String, dynamic>) {
      return v.map((k, value) => MapEntry(k, _toDouble(value)));
    }
    return {};
  }

  static Map<String, bool> _toBoolMap(dynamic v) {
    if (v is Map<String, dynamic>) {
      return v.map((k, value) => MapEntry(k, value == true));
    }
    return {};
  }

  static Map<String, List<String>> _toStringListMap(dynamic v) {
    if (v is Map<String, dynamic>) {
      return v.map((k, value) => MapEntry(k, (value as List<dynamic>).map((e) => '$e').toList()));
    }
    return {};
  }
}

class PeriodLog {
  PeriodLog({
    required this.id,
    required this.userId,
    required this.startDate,
    this.endDate,
    this.notes,
    this.symptoms,
  });

  final String id;
  final String userId;
  final String startDate;
  final String? endDate;
  final String? notes;
  final List<String>? symptoms;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'startDate': startDate,
    'endDate': endDate,
    'notes': notes,
    'symptoms': symptoms,
  };

  static PeriodLog fromJson(Map<String, dynamic> json) {
    return PeriodLog(
      id: json['id'] as String,
      userId: json['userId'] as String,
      startDate: json['startDate'] as String,
      endDate: json['endDate'] as String?,
      notes: json['notes'] as String?,
      symptoms: (json['symptoms'] as List<dynamic>?)?.map((e) => '$e').toList(),
    );
  }
}
