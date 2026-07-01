import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/notification.dart';
import '../models/reminder.dart';
import '../services/auth_provider.dart';
import '../services/storage_service.dart';
import '../utils/helpers.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<AppNotification> notifications = [];
  List<Reminder> reminders = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);   
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      notifications = StorageService.instance.getNotifications(user.id);
      reminders = StorageService.instance.getReminders(user.id);
      StorageService.instance.markAllNotificationsRead(user.id);
      context.read<AuthProvider>().refreshUnread();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _addReminder() {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '08:00');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New Reminder'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 8),
              TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Time (HH:MM)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                final reminder = Reminder(
                  id: generateId(),
                  userId: user.id,
                  title: titleCtrl.text.trim(),
                  description: '',
                  time: timeCtrl.text.trim(),
                  days: [1, 2, 3, 4, 5],
                  enabled: true,
                  type: 'custom',
                  createdAt: DateTime.now().toIso8601String(),
                );
                StorageService.instance.addReminder(reminder);
                setState(() => reminders = StorageService.instance.getReminders(user.id));
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Notifications'),
            Tab(text: 'Reminders'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNotifications(),
          _buildReminders(),
        ],
      ),
      floatingActionButton: _tabController.index == 1
          ? FloatingActionButton(
              onPressed: _addReminder,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildNotifications() {
    if (notifications.isEmpty) {
      return const Center(child: Text('No notifications yet.'));
    }
    return ListView.builder(
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        final notif = notifications[index];
        return ListTile(
          title: Text(notif.title),
          subtitle: Text(notif.message),
          trailing: Text(_timeAgo(DateTime.parse(notif.createdAt))),
        );
      },
    );
  }

  Widget _buildReminders() {
    if (reminders.isEmpty) {
      return const Center(child: Text('No reminders set.'));
    }
    return ListView.builder(
      itemCount: reminders.length,
      itemBuilder: (context, index) {
        final reminder = reminders[index];
        return SwitchListTile(
          value: reminder.enabled,
          onChanged: (val) {
            StorageService.instance.updateReminder(reminder.id, {'enabled': val});
            setState(() {
              reminders = StorageService.instance.getReminders(reminder.userId);
            });
          },
          title: Text(reminder.title),
          subtitle: Text('Time: ${reminder.time}'),
        );
      },
    );
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
