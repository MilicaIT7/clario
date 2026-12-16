import 'package:flutter/material.dart';
import 'package:clario/models/booking_model.dart';

class BookingsProvider with ChangeNotifier {
  static DateTime _day(int offset, int hour, [int minute = 0]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .add(Duration(days: offset, hours: hour, minutes: minute));
  }

  final List<BookingModel> _bookings = [
    BookingModel(
      id: "b1",
      studentId: "u1",
      studentName: "Milica Grujić",
      teacherId: "t1",
      teacherName: "Jelena Petrović",
      subject: "Matematika",
      date: _day(1, 17),
      durationMinutes: 60,
      online: false,
      location: "Bulevar oslobođenja 45, Novi Sad",
      price: 0,
      status: "Zakazan",
    ),
    BookingModel(
      id: "b2",
      studentId: "u1",
      studentName: "Milica Grujić",
      teacherId: "t2",
      teacherName: "Marko Ilić",
      subject: "Engleski jezik",
      date: _day(3, 18),
      durationMinutes: 45,
      online: true,
      price: 1200,
      paymentMethod: "PayPal",
      status: "Zakazan",
      meetingUrl: "https://meet.google.com/clario-engleski",
    ),
    BookingModel(
      id: "b3",
      studentId: "u1",
      studentName: "Milica Grujić",
      teacherId: "t3",
      teacherName: "Ana Kovačević",
      subject: "Programiranje",
      date: _day(-4, 14),
      durationMinutes: 90,
      online: false,
      location: "Narodnog fronta 12, Novi Sad",
      price: 2000,
      paymentMethod: "Lično",
      status: "Održan",
      materialUrl: "https://docs.google.com/document/d/clario-java-osnove",
    ),
    BookingModel(
      id: "b4",
      studentId: "u1",
      studentName: "Milica Grujić",
      teacherId: "t4",
      teacherName: "Stefan Jović",
      subject: "Hemija",
      date: _day(-9, 13),
      durationMinutes: 60,
      online: false,
      location: "Obrenićeva 10, Niš",
      price: 1300,
      paymentMethod: "Lično",
      status: "Otkazan",
    ),
    // Za profesorski prikaz
    BookingModel(
      id: "b5",
      studentId: "u4",
      studentName: "Luka Marić",
      teacherId: "t1",
      teacherName: "Jelena Petrović",
      subject: "Fizika",
      date: _day(2, 19),
      durationMinutes: 60,
      online: true,
      price: 1500,
      paymentMethod: "PayPal",
      status: "Zakazan",
    ),
    BookingModel(
      id: "b6",
      studentId: "u5",
      studentName: "Sara Đorđević",
      teacherId: "t1",
      teacherName: "Jelena Petrović",
      subject: "Matematika",
      date: _day(-2, 16),
      durationMinutes: 60,
      online: false,
      location: "Bulevar oslobođenja 45, Novi Sad",
      price: 1500,
      paymentMethod: "Lično",
      status: "Održan",
    ),
  ];

  List<BookingModel> get getBookings => _bookings;

  BookingModel? findById(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  // Učenik 

  List<BookingModel> bookingsForStudent(String? studentId) {
    if (studentId == null) return [];
    return _bookings.where((b) => b.studentId == studentId).toList();
  }

  List<BookingModel> upcomingFor(String? studentId) {
    final now = DateTime.now();
    final list = bookingsForStudent(studentId)
        .where((b) => b.status == "Zakazan" && b.date.isAfter(now))
        .toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  List<BookingModel> pastFor(String? studentId) {
    final now = DateTime.now();
    final list = bookingsForStudent(studentId)
        .where((b) => b.status != "Zakazan" || b.date.isBefore(now))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<BookingModel> materialsFor(String? studentId) {
    final list = bookingsForStudent(studentId)
        .where((b) => b.materialUrl != null)
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  bool hasBookedWith({required String studentId, required String teacherId}) {
    return _bookings.any((b) =>
        b.studentId == studentId &&
        b.teacherId == teacherId &&
        b.status != "Otkazan");
  }

  // Da li je prvi čas kod profesora besplatan za ovog korisnika
  bool isFreeFirstFor({
    required bool teacherOffersFree,
    required String teacherId,
    String? studentId,
  }) {
    if (!teacherOffersFree) return false;
    if (studentId == null) return true; // gost vidi ponudu
    return !hasBookedWith(studentId: studentId, teacherId: teacherId);
  }

  // Profesor 

  List<BookingModel> bookingsForTeacher(String? teacherId) {
    if (teacherId == null) return [];
    return _bookings.where((b) => b.teacherId == teacherId).toList();
  }

  List<BookingModel> upcomingForTeacher(String? teacherId) {
    final now = DateTime.now();
    final list = bookingsForTeacher(teacherId)
        .where((b) => b.status == "Zakazan" && b.date.isAfter(now))
        .toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  List<BookingModel> pastForTeacher(String? teacherId) {
    final now = DateTime.now();
    final list = bookingsForTeacher(teacherId)
        .where((b) => b.status != "Zakazan" || b.date.isBefore(now))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  // Održani časovi na kojima profesor još nije podelio materijal
  List<BookingModel> missingMaterialForTeacher(String? teacherId) {
    final now = DateTime.now();
    final list = bookingsForTeacher(teacherId)
        .where((b) =>
            b.status != "Otkazan" &&
            b.date.isBefore(now) &&
            b.materialUrl == null)
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  // Broj različitih učenika kod profesora (bez otkazanih)
  int studentsCountForTeacher(String? teacherId) {
    return bookingsForTeacher(teacherId)
        .where((b) => b.status != "Otkazan")
        .map((b) => b.studentId)
        .toSet()
        .length;
  }

  //  Zajedničko 

  bool isSlotTaken(String teacherId, DateTime date) {
    return _bookings.any((b) =>
        b.teacherId == teacherId &&
        b.status == "Zakazan" &&
        b.date.isAtSameMomentAs(date));
  }

  void addBooking(BookingModel booking) {
    _bookings.add(booking);
    notifyListeners();
  }

  void cancelBooking(String bookingId) {
    final b = findById(bookingId);
    if (b != null) b.status = "Otkazan";
    notifyListeners();
  }

  void setMaterial(String bookingId, String? url) {
    final b = findById(bookingId);
    if (b != null) b.materialUrl = url;
    notifyListeners();
  }

  void setMeetingUrl(String bookingId, String? url) {
    final b = findById(bookingId);
    if (b != null) b.meetingUrl = url;
    notifyListeners();
  }
}