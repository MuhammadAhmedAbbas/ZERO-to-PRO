class ProfileModel {
  final int? id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? country;
  final String? photo;
  final int xp;
  final int level;

  ProfileModel({
    this.id,
    required this.name,
    required this.email,
    this.photo,
    this.phoneNumber,
    this.country,
    this.xp = 0,
    this.level = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photo': photo,
      'phone_number': phoneNumber,
      'country': country,
      'xp': xp,
      'level': level,
    };
  }

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photo: map['photo'],
      phoneNumber: map['phone_number'],
      country: map['country'],
      xp: map['xp'] ?? 0,
      level: map['level'] ?? 1,
    );
  }

  ProfileModel copyWith({
    int? id,
    String? name,
    String? email,
    String? photo,
    String? phoneNumber,
    String? country,
    int? xp,
    int? level,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photo: photo ?? this.photo,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      country: country ?? this.country,
      xp: xp ?? this.xp,
      level: level ?? this.level,
    );
  }

  int get xpForNextLevel => level * 1000;
  int get xpProgress => xp % 1000;
  double get levelProgress => xpForNextLevel > 0 ? xpProgress / xpForNextLevel : 0.0;
}






