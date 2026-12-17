import 'package:flutter/material.dart';
import 'package:clario/models/teacher_model.dart';

class TeachersProvider with ChangeNotifier {
  // Probni podaci (u KT3 dolaze iz Firebase-a)
  final List<TeacherModel> _teachers = [
    TeacherModel(
      id: "t1",
      name: "Jelena Petrović",
      subjects: ["Matematika", "Fizika"],
      city: "Novi Sad",
      price: 1500,
      rating: 4.9,
      lessonsCount: 128,
      freeFirstLesson: true,
      inPerson: true,
      online: true,
      hours: ["09:00", "11:00", "16:00", "17:30", "19:00"],
      bio:
          "Profesorka matematike sa osam godina iskustva. Pomažem učenicima osnovne i srednje škole da savladaju gradivo i spreme se za prijemni ispit.",
      createdAt: DateTime.now().subtract(const Duration(days: 200)),
    ),
    TeacherModel(
      id: "t2",
      name: "Marko Ilić",
      subjects: ["Engleski jezik"],
      city: "Beograd",
      price: 1200,
      rating: 4.7,
      lessonsCount: 86,
      freeFirstLesson: false,
      inPerson: false,
      online: true,
      hours: ["08:00", "12:00", "18:00", "20:00", "21:00"],
      bio:
          "Diplomirani anglista. Časove držim isključivo online, sa fokusom na konverzaciju i pripremu za IELTS i Cambridge ispite.",
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    ),
    TeacherModel(
      id: "t3",
      name: "Ana Kovačević",
      subjects: ["Programiranje", "Matematika"],
      city: "Novi Sad",
      price: 2000,
      rating: 5.0,
      lessonsCount: 54,
      freeFirstLesson: true,
      inPerson: true,
      online: false,
      hours: ["10:00", "14:00", "15:30"],
      bio:
          "Softverska inženjerka. Učim studente osnovama programiranja u Javi i Pythonu, kroz praktične zadatke i male projekte.",
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    TeacherModel(
      id: "t4",
      name: "Stefan Jović",
      subjects: ["Hemija", "Biologija"],
      city: "Niš",
      price: 1300,
      rating: 4.6,
      lessonsCount: 37,
      freeFirstLesson: false,
      inPerson: true,
      online: true,
      hours: ["09:30", "13:00", "17:00", "18:30"],
      bio:
          "Student medicine. Pomažem srednjoškolcima u pripremi za prijemni iz hemije i biologije, uz zbirke i testove iz prethodnih godina.",
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    TeacherModel(
      id: "t5",
      name: "Milena Nikolić",
      subjects: ["Srpski jezik", "Književnost"],
      city: "Šabac",
      price: 1100,
      rating: 4.8,
      lessonsCount: 72,
      freeFirstLesson: false,
      inPerson: true,
      online: true,
      hours: ["10:30", "15:00", "18:00"],
      bio:
          "Profesorka srpskog jezika i književnosti. Pomažem u pisanju sastava, analizi lektire i pripremi za završni ispit i prijemni.",
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  List<TeacherModel> get getTeachers => _teachers;

  // Za "Novi profesori" na početnoj
  List<TeacherModel> get newestTeachers {
    final list = [..._teachers];
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  TeacherModel? findById(String id) {
    for (final t in _teachers) {
      if (t.id == id) return t;
    }
    return null;
  }

  // Pretraga po imenu ili predmetu
  List<TeacherModel> searchQuery(String searchText) {
    final query = searchText.toLowerCase().trim();
    if (query.isEmpty) return _teachers;
    return _teachers.where((t) {
      final name = t.name.toLowerCase();
      final subjects = t.subjects.join(" ").toLowerCase();
      return name.contains(query) || subjects.contains(query);
    }).toList();
  }

    // Svi predmeti koje profesori predaju (za filtere)
  List<String> get allSubjects {
    final set = <String>{};
    for (final t in _teachers) {
      set.addAll(t.subjects);
    }
    final list = set.toList();
    list.sort();
    return list;
  }

  // Svi gradovi u kojima se drže časovi uživo (za filtere)
  List<String> get allCities {
    final set = <String>{};
    for (final t in _teachers) {
      if (t.inPerson) set.add(t.city);
    }
    final list = set.toList();
    list.sort();
    return list;
  }

  // Pretraga + filteri zajedno
  List<TeacherModel> filterTeachers({
    String query = "",
    String? subject,
    String? city,
    bool onlyOnline = false,
  }) {
    return searchQuery(query).where((t) {
      if (subject != null && !t.subjects.contains(subject)) return false;
      if (city != null && (!t.inPerson || t.city != city)) return false;
      if (onlyOnline && !t.online) return false;
      return true;
    }).toList();
  }
  
  // Najbolje ocenjeni profesori (za "Preporučeni profesori")
  List<TeacherModel> get topRated {
    final list = [..._teachers];
    list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  // Dodaje novog profesora ili menja postojećeg (ponuda profesora)
  void upsertTeacher(TeacherModel teacher) {
    final index = _teachers.indexWhere((t) => t.id == teacher.id);
    if (index == -1) {
      _teachers.add(teacher);
    } else {
      _teachers[index] = teacher;
    }
    notifyListeners();
  }

  // Admin uklanja ponudu profesora
  void removeTeacher(String teacherId) {
    _teachers.removeWhere((t) => t.id == teacherId);
    notifyListeners();
  }

  // Admin uklanja jedan termin profesora
  void removeHour(String teacherId, String hour) {
    final index = _teachers.indexWhere((t) => t.id == teacherId);
    if (index == -1) return;
    final t = _teachers[index];
    _teachers[index] =
        t.copyWith(hours: t.hours.where((h) => h != hour).toList());
    notifyListeners();
  }

  // Kad profesor promeni ime u ličnim podacima
  void renameTeacher(String teacherId, String name) {
    final index = _teachers.indexWhere((t) => t.id == teacherId);
    if (index == -1) return;
    _teachers[index] = _teachers[index].copyWith(name: name);
    notifyListeners();
  }
}