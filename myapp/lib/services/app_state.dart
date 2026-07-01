import 'package:flutter/material.dart';

import '../models/analysis_models.dart';
import '../models/notification.dart';
import '../services/storage_service.dart';
import '../utils/analysis_engine.dart';
import '../utils/helpers.dart';

class AppState extends ChangeNotifier {
  AppState({StorageService? storage}) : _storage = storage ?? StorageService.instance;

  final StorageService _storage;

  Map<String, double> bloodValues = AnalysisEngine.defaultBloodValues();
  PersonalInfo personalInfo = PersonalInfo();
  Map<String, bool> symptoms = AnalysisEngine.defaultSymptoms();
  Map<String, double> ultrasound = AnalysisEngine.defaultUltrasoundValues();
  AnalysisResult? result;
  bool hasAnalyzed = false;
  String stressLevel = 'medium';
  String physicalActivity = 'light';

  void setBloodValues(Map<String, double> values) {
    bloodValues = values;
    notifyListeners();
  }

  void setPersonalInfo(PersonalInfo info) {
    personalInfo = info;
    notifyListeners();
  }

  void setSymptoms(Map<String, bool> values) {
    symptoms = values;
    notifyListeners();
  }

  void setUltrasound(Map<String, double> values) {
    ultrasound = values;
    notifyListeners();
  }

  void setStressLevel(String value) {
    stressLevel = value;
    notifyListeners();
  }

  void setPhysicalActivity(String value) {
    physicalActivity = value;
    notifyListeners();
  }

  AnalysisResult analyze({String? userId}) {
    final res = AnalysisEngine.runFullAnalysis(
      blood: bloodValues,
      personal: personalInfo,
      symptoms: symptoms,
      ultrasound: ultrasound,
    );
    result = res;
    hasAnalyzed = true;

    if (userId != null && userId.isNotEmpty) {
      final record = AnalysisRecord(
        id: generateId(),
        userId: userId,
        date: DateTime.now().toIso8601String(),
        riskScore: res.riskScore,
        riskLevel: res.riskLevel,
        diagnosis: res.diagnosis,
        phenotype: res.phenotype.phenotype,
        bloodValues: bloodValues,
        symptoms: symptoms,
        recommendations: {
          'diet': res.recommendations.diet,
          'exercise': res.recommendations.exercise,
          'lifestyle': res.recommendations.lifestyle,
          'medical': res.recommendations.medical,
          'supplements': res.recommendations.supplements,
        },
      );
      _storage.saveAnalysis(record);
      _storage.addNotification(
        userId,
        AppNotification(
          id: generateId(),
          userId: userId,
          title: 'Analysis Complete',
          message: 'Your risk score is ${res.riskScore}% - ${res.riskLevel}. View results for details.',
          type: res.riskScore >= 60 ? 'warning' : 'success',
          read: false,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }

    notifyListeners();
    return res;
  }

  void resetAll() {
    bloodValues = AnalysisEngine.defaultBloodValues();
    personalInfo = PersonalInfo();
    symptoms = AnalysisEngine.defaultSymptoms();
    ultrasound = AnalysisEngine.defaultUltrasoundValues();
    result = null;
    hasAnalyzed = false;
    stressLevel = 'medium';
    physicalActivity = 'light';
    notifyListeners();
  }
}
