import 'dart:typed_data';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // "student", "teacher" ili "admin"
  final Uint8List? imageBytes;
  String? teacherId; // za profesora: id njegovog profila u ponudi
  bool active; // admin može da deaktivira nalog

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.imageBytes,
    this.teacherId,
    this.active = true,
  });

  UserModel copyWith({
    String? name,
    String? email,
    Uint8List? imageBytes,
    bool removeImage = false,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role,
      imageBytes: removeImage ? null : (imageBytes ?? this.imageBytes),
      teacherId: teacherId,
      active: active,
    );
  }

  String get roleLabel {
    switch (role) {
      case "teacher":
        return "Profesor";
      case "admin":
        return "Administrator";
      default:
        return "Učenik";
    }
  }

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}