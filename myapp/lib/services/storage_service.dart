import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/analysis_models.dart';
import '../models/appointment.dart';
import '../models/chat_message.dart';
import '../models/notification.dart';
import '../models/reminder.dart';
import '../models/user.dart';
import '../utils/helpers.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _store {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('StorageService not initialized');
    }
    return prefs;
  }

  // Users and session
  List<User> getUsers() {
    final raw = _store.getString('ova_users_v2');
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }

  void saveUsers(List<User> users) {
    _store.setString('ova_users_v2', jsonEncode(users.map((e) => e.toJson()).toList()));
  }

  String? getCurrentUserId() => _store.getString('ova_session_uid');

  void setCurrentUserId(String? id) {
    if (id == null) {
      _store.remove('ova_session_uid');
    } else {
      _store.setString('ova_session_uid', id);
    }
  }

  User? getCurrentUser() {
    final uid = getCurrentUserId();
    if (uid == null) return null;
    final match = getUsers().firstWhere(
      (u) => u.id == uid,
      orElse: () => User(id: '', name: '', email: '', passwordHash: '', createdAt: ''),
    );
    return match.id.isEmpty ? null : match;
  }

  ({bool ok, User? user, String? error}) register(String name, String email, String password) {
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    if (trimmedEmail.isEmpty || password.isEmpty || trimmedName.isEmpty) {
      return (ok: false, user: null, error: 'All fields are required');
    }
    if (password.length < 6) {
      return (ok: false, user: null, error: 'Password must be at least 6 characters');
    }

    final users = getUsers();
    if (users.any((u) => u.email == trimmedEmail)) {
      return (ok: false, user: null, error: 'Email already registered. Please sign in.');
    }

    final newUser = User(
      id: generateId(),
      name: trimmedName,
      email: trimmedEmail,
      passwordHash: password,
      createdAt: DateTime.now().toIso8601String(),
    );

    saveUsers([...users, newUser]);
    setCurrentUserId(newUser.id);

    addNotification(newUser.id, AppNotification(
      id: generateId(),
      userId: newUser.id,
      title: 'Welcome to Ova AI',
      message: 'Your account is ready. Start your assessment to get insights.',
      type: 'success',
      read: false,
      createdAt: DateTime.now().toIso8601String(),
    ));

    return (ok: true, user: newUser.copyWith(), error: null);
  }

  ({bool ok, User? user, String? error}) login(String email, String password) {
    final trimmedEmail = email.trim().toLowerCase();
    final users = getUsers();
    if (users.isEmpty) {
      return (ok: false, user: null, error: 'No account found. Please register.');
    }

    final user = users.firstWhere(
      (u) => u.email == trimmedEmail,
      orElse: () => User(id: '', name: '', email: '', passwordHash: '', createdAt: ''),
    );

    if (user.id.isEmpty) {
      return (ok: false, user: null, error: 'No account found with this email.');
    }

    if (user.passwordHash != password) {
      return (ok: false, user: null, error: 'Incorrect password.');
    }

    setCurrentUserId(user.id);
    return (ok: true, user: user.copyWith(), error: null);
  }

  void logout() {
    setCurrentUserId(null);
  }

  User? updateProfile(String userId, Map<String, dynamic> updates) {
    final users = getUsers();
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx == -1) return null;

    final updated = users[idx].copyWith(
      name: updates['name'] as String?,
      phone: updates['phone'] as String?,
      age: updates['age'] as int?,
      weight: updates['weight'] as double?,
      height: updates['height'] as double?,
      avatar: updates['avatar'] as String?,
    );

    users[idx] = updated;
    saveUsers(users);
    return updated;
  }

  // Analyses
  List<AnalysisRecord> getAnalyses(String userId) {
    final raw = _store.getString('ova_analyses');
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => AnalysisRecord.fromJson(e as Map<String, dynamic>))
        .where((a) => a.userId == userId)
        .toList();
  }

  AnalysisRecord saveAnalysis(AnalysisRecord record) {
    final raw = _store.getString('ova_analyses');
    final decoded = raw == null || raw.isEmpty ? <dynamic>[] : jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => AnalysisRecord.fromJson(e as Map<String, dynamic>)).toList();
    list.insert(0, record);
    _store.setString('ova_analyses', jsonEncode(list.map((e) => e.toJson()).toList()));
    return record;
  }

  void deleteAnalysis(String id) {
    final raw = _store.getString('ova_analyses');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => AnalysisRecord.fromJson(e as Map<String, dynamic>)).toList();
    list.removeWhere((a) => a.id == id);
    _store.setString('ova_analyses', jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  // Period logs
  List<PeriodLog> getPeriods(String userId) {
    final raw = _store.getString('ova_periods');
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => PeriodLog.fromJson(e as Map<String, dynamic>))
        .where((p) => p.userId == userId)
        .toList();
  }

  PeriodLog addPeriod(String userId, String startDate) {
    final log = PeriodLog(id: generateId(), userId: userId, startDate: startDate);
    final raw = _store.getString('ova_periods');
    final decoded = raw == null || raw.isEmpty ? <dynamic>[] : jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => PeriodLog.fromJson(e as Map<String, dynamic>)).toList();
    list.insert(0, log);
    _store.setString('ova_periods', jsonEncode(list.map((e) => e.toJson()).toList()));
    return log;
  }

  void deletePeriod(String id) {
    final raw = _store.getString('ova_periods');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => PeriodLog.fromJson(e as Map<String, dynamic>)).toList();
    list.removeWhere((p) => p.id == id);
    _store.setString('ova_periods', jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  // Reminders
  List<Reminder> getReminders(String userId) {
    final raw = _store.getString('ova_reminders');
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Reminder.fromJson(e as Map<String, dynamic>))
        .where((r) => r.userId == userId)
        .toList();
  }

  Reminder addReminder(Reminder reminder) {
    final raw = _store.getString('ova_reminders');
    final decoded = raw == null || raw.isEmpty ? <dynamic>[] : jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => Reminder.fromJson(e as Map<String, dynamic>)).toList();
    list.insert(0, reminder);
    _store.setString('ova_reminders', jsonEncode(list.map((e) => e.toJson()).toList()));
    return reminder;
  }

  void updateReminder(String id, Map<String, dynamic> updates) {
    final raw = _store.getString('ova_reminders');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => Reminder.fromJson(e as Map<String, dynamic>)).toList();
    final idx = list.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final current = list[idx];
    list[idx] = Reminder(
      id: current.id,
      userId: current.userId,
      title: updates['title'] as String? ?? current.title,
      description: updates['description'] as String? ?? current.description,
      time: updates['time'] as String? ?? current.time,
      days: (updates['days'] as List<int>?) ?? current.days,
      enabled: updates['enabled'] as bool? ?? current.enabled,
      type: updates['type'] as String? ?? current.type,
      createdAt: current.createdAt,
    );
    _store.setString('ova_reminders', jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  void deleteReminder(String id) {
    final raw = _store.getString('ova_reminders');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => Reminder.fromJson(e as Map<String, dynamic>)).toList();
    list.removeWhere((r) => r.id == id);
    _store.setString('ova_reminders', jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  void seedDefaultReminders(String userId) {
    final existing = getReminders(userId);
    if (existing.isNotEmpty) return;
    final now = DateTime.now().toIso8601String();
    final defaults = [
      Reminder(
        id: generateId(),
        userId: userId,
        title: 'Morning Medication',
        description: 'Take prescribed medications',
        time: '08:00',
        days: [1, 2, 3, 4, 5],
        enabled: true,
        type: 'medication',
        createdAt: now,
      ),
      Reminder(
        id: generateId(),
        userId: userId,
        title: 'Evening Walk',
        description: '30 minutes of light exercise',
        time: '18:00',
        days: [1, 3, 5],
        enabled: true,
        type: 'exercise',
        createdAt: now,
      ),
      Reminder(
        id: generateId(),
        userId: userId,
        title: 'Period Tracker',
        description: 'Log your menstrual cycle',
        time: '09:00',
        days: [0, 6],
        enabled: true,
        type: 'period',
        createdAt: now,
      ),
    ];
    for (final reminder in defaults) {
      addReminder(reminder);
    }
  }

  // Notifications
  List<AppNotification> getNotifications(String userId) {
    final raw = _store.getString('ova_notifications');
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
        .where((n) => n.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  AppNotification addNotification(String userId, AppNotification notification) {
    final raw = _store.getString('ova_notifications');
    final decoded = raw == null || raw.isEmpty ? <dynamic>[] : jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
    list.insert(0, notification);
    _store.setString('ova_notifications', jsonEncode(list.map((e) => e.toJson()).toList()));
    return notification;
  }

  void markNotificationRead(String id) {
    final raw = _store.getString('ova_notifications');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
    final idx = list.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    final current = list[idx];
    list[idx] = AppNotification(
      id: current.id,
      userId: current.userId,
      title: current.title,
      message: current.message,
      type: current.type,
      read: true,
      createdAt: current.createdAt,
    );
    _store.setString('ova_notifications', jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  void markAllNotificationsRead(String userId) {
    final raw = _store.getString('ova_notifications');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
    final updated = list.map((n) {
      if (n.userId != userId) return n;
      return AppNotification(
        id: n.id,
        userId: n.userId,
        title: n.title,
        message: n.message,
        type: n.type,
        read: true,
        createdAt: n.createdAt,
      );
    }).toList();
    _store.setString('ova_notifications', jsonEncode(updated.map((e) => e.toJson()).toList()));
  }

  void deleteNotification(String id) {
    final raw = _store.getString('ova_notifications');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
    list.removeWhere((n) => n.id == id);
    _store.setString('ova_notifications', jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  int unreadCount(String userId) {
    return getNotifications(userId).where((n) => !n.read).length;
  }

  // Appointments
  List<Appointment> getAppointments(String userId) {
    final raw = _store.getString('ova_appointments');
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
        .where((a) => a.userId == userId)
        .toList();
  }

  Appointment addAppointment(Appointment appointment) {
    final raw = _store.getString('ova_appointments');
    final decoded = raw == null || raw.isEmpty ? <dynamic>[] : jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => Appointment.fromJson(e as Map<String, dynamic>)).toList();
    list.insert(0, appointment);
    _store.setString('ova_appointments', jsonEncode(list.map((e) => e.toJson()).toList()));
    return appointment;
  }

  void updateAppointment(String id, Map<String, dynamic> updates) {
    final raw = _store.getString('ova_appointments');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => Appointment.fromJson(e as Map<String, dynamic>)).toList();
    final idx = list.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final current = list[idx];
    list[idx] = Appointment(
      id: current.id,
      userId: current.userId,
      doctorName: current.doctorName,
      specialty: current.specialty,
      date: updates['date'] as String? ?? current.date,
      time: updates['time'] as String? ?? current.time,
      location: updates['location'] as String? ?? current.location,
      status: updates['status'] as String? ?? current.status,
      notes: updates['notes'] as String? ?? current.notes,
      createdAt: current.createdAt,
    );
    _store.setString('ova_appointments', jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  void deleteAppointment(String id) {
    final raw = _store.getString('ova_appointments');
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded.map((e) => Appointment.fromJson(e as Map<String, dynamic>)).toList();
    list.removeWhere((a) => a.id == id);
    _store.setString('ova_appointments', jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  // Chat
  List<ChatMessage> getChatHistory(String userId) {
    final raw = _store.getString('ova_chat_$userId');
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  void saveChatHistory(String userId, List<ChatMessage> messages) {
    final trimmed = messages.length > 100 ? messages.sublist(messages.length - 100) : messages;
    _store.setString('ova_chat_$userId', jsonEncode(trimmed.map((e) => e.toJson()).toList()));
  }

  void clearChat(String userId) {
    _store.remove('ova_chat_$userId');
  }
}

