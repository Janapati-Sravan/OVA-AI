import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_provider.dart';
import '../services/storage_service.dart';
import '../utils/helpers.dart';
import '../widgets/section_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool editing = false;
  late final TextEditingController nameCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController ageCtrl;
  late final TextEditingController weightCtrl;
  late final TextEditingController heightCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController();
    phoneCtrl = TextEditingController();
    ageCtrl = TextEditingController();
    weightCtrl = TextEditingController();
    heightCtrl = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      nameCtrl.text = user.name;
      phoneCtrl.text = user.phone ?? '';
      ageCtrl.text = user.age?.toString() ?? '';
      weightCtrl.text = user.weight?.toString() ?? '';
      heightCtrl.text = user.height?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    ageCtrl.dispose();
    weightCtrl.dispose();
    heightCtrl.dispose();
    super.dispose();
  }

  void _save() {
    context.read<AuthProvider>().updateProfile(
      name: nameCtrl.text.trim(),
      phone: phoneCtrl.text.trim(),
      age: int.tryParse(ageCtrl.text),
      weight: double.tryParse(weightCtrl.text),
      height: double.tryParse(heightCtrl.text),
    );
    setState(() => editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('No user')));
    }

    final analyses = StorageService.instance.getAnalyses(user.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'Profile',
            trailing: TextButton(
              onPressed: () => setState(() => editing = !editing),
              child: Text(editing ? 'Cancel' : 'Edit'),
            ),
            child: editing
                ? Column(
                    children: [
                      TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
                      const SizedBox(height: 8),
                      TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
                      const SizedBox(height: 8),
                      TextField(controller: ageCtrl, decoration: const InputDecoration(labelText: 'Age')),
                      const SizedBox(height: 8),
                      TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: 'Weight (kg)')),
                      const SizedBox(height: 8),
                      TextField(controller: heightCtrl, decoration: const InputDecoration(labelText: 'Height (cm)')),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _save, child: const Text('Save')),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(user.email, style: const TextStyle(fontSize: 12)),
                      if (user.phone != null && user.phone!.isNotEmpty)
                        Text('Phone: ${user.phone}', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
          ),
          SectionCard(
            title: 'Assessments',
            child: analyses.isEmpty
                ? const Text('No assessments yet.', style: TextStyle(fontSize: 12))
                : Column(
                    children: analyses.take(3).map((a) {
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(a.diagnosis, style: const TextStyle(fontSize: 12)),
                        subtitle: Text(formatShortDate(DateTime.parse(a.date)), style: const TextStyle(fontSize: 11)),
                        trailing: Text('${a.riskScore.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12)),
                      );
                    }).toList(),
                  ),
          ),
          SectionCard(
            title: 'Privacy',
            child: const Text(
              'All health data is stored locally on your device. This is a screening tool only.',
              style: TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 24, 76, 97)),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
