class Appointment {
  Appointment({
    required this.id,
    required this.userId,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.location,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String doctorName;
  final String specialty;
  final String date;
  final String time;
  final String location;
  final String status;
  final String? notes;
  final String createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'doctorName': doctorName,
    'specialty': specialty,
    'date': date,
    'time': time,
    'location': location,
    'status': status,
    'notes': notes,
    'createdAt': createdAt,
  };

  static Appointment fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] as String,
      userId: json['userId'] as String,
      doctorName: json['doctorName'] as String,
      specialty: json['specialty'] as String,
      date: json['date'] as String,
      time: json['time'] as String,
      location: json['location'] as String,
      status: json['status'] as String,
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] as String,
    );
  }
}
