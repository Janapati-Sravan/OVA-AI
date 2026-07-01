class User {
  User({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
    this.phone,
    this.age,
    this.weight,
    this.height,
    this.avatar,
  });

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String createdAt;
  final String? phone;
  final int? age;
  final double? weight;
  final double? height;
  final String? avatar;

  User copyWith({
    String? name,
    String? phone,
    int? age,
    double? weight,
    double? height,
    String? avatar,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email,
      passwordHash: passwordHash,
      createdAt: createdAt,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      avatar: avatar ?? this.avatar,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'createdAt': createdAt,
    'phone': phone,
    'age': age,
    'weight': weight,
    'height': height,
    'avatar': avatar,
  };

  static User fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAt: json['createdAt'] as String,
      phone: json['phone'] as String?,
      age: json['age'] is int ? json['age'] as int : int.tryParse('${json['age']}'),
      weight: json['weight'] is num ? (json['weight'] as num).toDouble() : double.tryParse('${json['weight']}'),
      height: json['height'] is num ? (json['height'] as num).toDouble() : double.tryParse('${json['height']}'),
      avatar: json['avatar'] as String?,
    );
  }
}
