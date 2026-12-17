import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:clario/models/user_model.dart';

class _Account {
  final UserModel user;
  final String password;
  _Account(this.user, this.password);
}

class UserProvider with ChangeNotifier {
  UserModel? _user;

  final List<_Account> _accounts = [
    _Account(
      UserModel(
        id: "u1",
        name: "Milica Grujić",
        email: "ucenik@clario.rs",
        role: "student",
      ),
      "123456",
    ),
    _Account(
      UserModel(
        id: "u2",
        name: "Jelena Petrović",
        email: "profesor@clario.rs",
        role: "teacher",
        teacherId: "t1",
      ),
      "123456",
    ),
    _Account(
      UserModel(
        id: "u3",
        name: "Admin Clario",
        email: "admin@clario.rs",
        role: "admin",
      ),
      "123456",
    ),
  ];

  UserModel? get getUser => _user;
  bool get isLoggedIn => _user != null;

  // Svi korisnici (za admina)
  List<UserModel> get allUsers => _accounts.map((a) => a.user).toList();

  int _indexOf(String userId) =>
      _accounts.indexWhere((a) => a.user.id == userId);

  _Account? _findAccount(String email) {
    final e = email.trim().toLowerCase();
    for (final a in _accounts) {
      if (a.user.email.toLowerCase() == e) return a;
    }
    return null;
  }

  bool emailExists(String email) => _findAccount(email) != null;

  // Vraća poruku o grešci ili null ako je prijava uspela
  String? login({required String email, required String password}) {
    final account = _findAccount(email);
    if (account == null) {
      return "Nalog sa ovom email adresom ne postoji.";
    }
    if (account.password != password) {
      return "Pogrešna lozinka.";
    }
    if (!account.user.active) {
      return "Nalog je deaktiviran. Obrati se administratoru.";
    }
    _user = account.user;
    notifyListeners();
    return null;
  }

  // Vraća poruku o grešci ili null ako je registracija uspela
  String? register({required UserModel user, required String password}) {
    if (_findAccount(user.email) != null) {
      return "Nalog sa ovom email adresom već postoji.";
    }
    _accounts.add(_Account(user, password));
    _user = user;
    notifyListeners();
    return null;
  }

  // Izmena ličnih podataka prijavljenog korisnika
  String? updateProfile({
    required String name,
    required String email,
    Uint8List? imageBytes,
    bool removeImage = false,
  }) {
    final current = _user;
    if (current == null) return "Nisi prijavljen.";
    final other = _findAccount(email);
    if (other != null && other.user.id != current.id) {
      return "Nalog sa ovom email adresom već postoji.";
    }
    final index = _indexOf(current.id);
    final updated = current.copyWith(
      name: name,
      email: email,
      imageBytes: imageBytes,
      removeImage: removeImage,
    );
    _accounts[index] = _Account(updated, _accounts[index].password);
    _user = updated;
    notifyListeners();
    return null;
  }

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void setTeacherId(String teacherId) {
    _user?.teacherId = teacherId;
    notifyListeners();
  }

  // Admin 

  void setActive(String userId, bool active) {
    final index = _indexOf(userId);
    if (index != -1) _accounts[index].user.active = active;
    notifyListeners();
  }

  void deleteUser(String userId) {
    _accounts.removeWhere((a) => a.user.id == userId);
    notifyListeners();
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}