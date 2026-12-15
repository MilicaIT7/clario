class BookingModel {
  final String id;
  final String teacherId;
  final String teacherName;
  final String subject;
  final DateTime date;
  final int durationMinutes;
  final bool online;
  final String? location;
  final int price; // 0 = besplatan čas
  final String? paymentMethod; // "Lično", "PayPal" ili null za besplatan
  String status; // "Zakazan", "Održan", "Otkazan"
  String? materialUrl;

  BookingModel({
    required this.id,
    required this.teacherId,
    required this.teacherName,
    required this.subject,
    required this.date,
    required this.durationMinutes,
    required this.online,
    this.location,
    required this.price,
    this.paymentMethod,
    required this.status,
    this.materialUrl,
  });
}