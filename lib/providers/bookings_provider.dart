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
      teacherId: "t2",
      teacherName: "Marko Ilić",
      subject: "Engleski jezik",
      date: _day(3, 18),
      durationMinutes: 45,
      online: true,
      price: 1200,
      status: "Zakazan",
    ),
    BookingModel(
      id: "b3",
      teacherId: "t3",
      teacherName: "Ana Kovačević",
      subject: "Programiranje",
      date: _day(-4, 14),
      durationMinutes: 90,
      online: false,
      location: "Narodnog fronta 12, Novi Sad",
      price: 2000,
      status: "Održan",
      materialUrl: "https://docs.google.com/document/d/clario-java-osnove",
    ),
    BookingModel(
      id: "b4",
      teacherId: "t4",
      teacherName: "Stefan Jović",
      subject: "Hemija",
      date: _day(-9, 13),
      durationMinutes: 60,
      online: false,
      location: "Obrenićeva 10, Niš",
      price: 1300,
      status: "Otkazan",
    ),
  ];

  List<BookingModel> get getBookings => _bookings;

  // Zakazani časovi koji tek dolaze, najbliži prvi
  List<BookingModel> get upcoming {
    final now = DateTime.now();
    final list = _bookings
        .where((b) => b.status == "Zakazan" && b.date.isAfter(now))
        .toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  // Održani, otkazani i prošli časovi, najnoviji prvi
  List<BookingModel> get past {
    final now = DateTime.now();
    final list = _bookings
        .where((b) => b.status != "Zakazan" || b.date.isBefore(now))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }
}