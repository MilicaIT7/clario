import 'dart:typed_data';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // "student", "profesor" ili "admin"
  final Uint8List? imageBytes;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.imageBytes,
  });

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