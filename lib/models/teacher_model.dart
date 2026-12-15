class TeacherModel {
  final String id;
  final String name;
  final List<String> subjects;
  final String city;
  final int price;
  final double rating;
  final int lessonsCount;
  final bool freeFirstLesson;
  final bool inPerson;
  final bool online;
  final List<String> hours;
  final String bio;
  final DateTime createdAt;

  TeacherModel({
    required this.id,
    required this.name,
    required this.subjects,
    required this.city,
    required this.price,
    required this.rating,
    required this.lessonsCount,
    required this.freeFirstLesson,
    required this.inPerson,
    required this.online,
    required this.hours,
    required this.bio,
    required this.createdAt,
  });
}