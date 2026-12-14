class MyValidators {
  static String? displayNameValidator(String? displayName) {
    if (displayName == null || displayName.trim().isEmpty) {
      return "Unesi ime i prezime";
    }
    if (displayName.trim().length < 3 || displayName.trim().length > 40) {
      return "Ime mora imati između 3 i 40 karaktera";
    }
    return null;
  }

  static String? emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Unesi email adresu";
    }
    if (!RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$')
        .hasMatch(value.trim())) {
      return "Email adresa nije ispravna";
    }
    return null;
  }

  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Unesi lozinku";
    }
    if (value.length < 6) {
      return "Lozinka mora imati najmanje 6 karaktera";
    }
    return null;
  }

  static String? repeatPasswordValidator({String? value, String? password}) {
    if (value == null || value.isEmpty) {
      return "Ponovi lozinku";
    }
    if (value != password) {
      return "Lozinke se ne poklapaju";
    }
    return null;
  }
}