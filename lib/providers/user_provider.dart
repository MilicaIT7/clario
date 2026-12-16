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

  _Account? _findAccount(String email) {
    final e = email.trim().toLowerCase();
    for (final a in _accounts) {
      if (a.user.email.toLowerCase() == e) return a;
    }
    return null;
  }

  // Vraća poruku o grešci ili null ako je prijava uspela
  String? login({required String email, required String password}) {
    final account = _findAccount(email);
    if (account == null) {
      return "Nalog sa ovom email adresom ne postoji.";
    }
    if (account.password != password) {
      return "Pogrešna lozinka.";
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

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void logout() {
    _user = null;
    notifyListeners();
  }

  // Povezuje prijavljenog profesora sa njegovim profilom u ponudi
  void setTeacherId(String teacherId) {
    _user?.teacherId = teacherId;
    notifyListeners();
  }
}