import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/appointment.dart';
import '../services/auth_provider.dart';
import '../services/storage_service.dart';
import '../utils/helpers.dart';
import '../widgets/section_card.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final doctors = const [
    {
      'id': 'd1',
      'name': 'Dr. Priya Sharma',
      'specialty': 'Gynecologist',
      'location': 'Mumbai',
      'fee': 'INR 800',
    },
    {
      'id': 'd2',
      'name': 'Dr. Ananya Reddy',
      'specialty': 'Reproductive Endocrinologist',
      'location': 'Delhi',
      'fee': 'INR 1200',
    },
    {
      'id': 'd3',
      'name': 'Dr. Meera Iyer',
      'specialty': 'Gynecologist',
      'location': 'Bangalore',
      'fee': 'INR 1000',
    },
  ];

  List<Appointment> appointments = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      appointments = StorageService.instance.getAppointments(user.id);
    }
  }

  Future<void> _bookDoctor(Map<String, String> doc) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final dateCtrl = TextEditingController();
    final timeCtrl = TextEditingController();

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Book ${doc['name']}', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextField(
                controller: dateCtrl,
                decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: timeCtrl,
                decoration: const InputDecoration(labelText: 'Time (HH:MM)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Confirm Appointment'),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (result == true && dateCtrl.text.isNotEmpty && timeCtrl.text.isNotEmpty) {
      final appointment = Appointment(
        id: generateId(),
        userId: user.id,
        doctorName: doc['name']!,
        specialty: doc['specialty']!,
        date: dateCtrl.text,
        time: timeCtrl.text,
        location: doc['location']!,
        status: 'upcoming',
        createdAt: DateTime.now().toIso8601String(),
      );
      StorageService.instance.addAppointment(appointment);
      setState(() => appointments = StorageService.instance.getAppointments(user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Find Doctors', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...doctors.map((doc) => SectionCard(
              title: doc['name']!,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doc['specialty']!, style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('Location: ${doc['location']}', style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('Fee: ${doc['fee']}', style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => _bookDoctor(doc),
                    child: const Text('Book Appointment'),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Upcoming Appointments',
          child: appointments.isEmpty
              ? const Text('No appointments yet.', style: TextStyle(fontSize: 12))
              : Column(
                  children: appointments.map((apt) {
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(apt.doctorName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      subtitle: Text('${apt.date} at ${apt.time}', style: const TextStyle(fontSize: 11)),
                      trailing: Text(apt.status, style: const TextStyle(fontSize: 11)),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}
