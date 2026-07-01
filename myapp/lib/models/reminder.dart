class Reminder {
  Reminder({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.time,
    required this.days,
    required this.enabled,
    required this.type,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final String description;
  final String time;
  final List<int> days;
  final bool enabled;
  final String type;
  final String createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'description': description,
    'time': time,
    'days': days,
    'enabled': enabled,
    'type': type,
    'createdAt': createdAt,
  };

  static Reminder fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      userId: json['userId'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      time: json['time'] as String,
      days: (json['days'] as List<dynamic>).map((e) => int.tryParse('$e') ?? 0).toList(),
      enabled: json['enabled'] == true,
      type: json['type'] as String,
      createdAt: json['createdAt'] as String,
    );
  }
}
