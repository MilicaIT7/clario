import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/models/booking_model.dart';
import 'package:clario/models/teacher_model.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/screens/auth/login.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/label_text.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';

class SlotPickerSheet extends StatefulWidget {
  const SlotPickerSheet({super.key, required this.teacher});

  final TeacherModel teacher;

  // Otvara panel za zakazivanje, uz proveru ko je prijavljen
  static Future<void> show(BuildContext context, TeacherModel teacher) async {
    final user = Provider.of<UserProvider>(context, listen: false).getUser;

    // Gost mora prvo da se prijavi
    if (user == null) {
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        isError: false,
        subtitle: "Prijavi se da zakažeš čas.",
        confirmText: "Prijavi se",
        fct: () => Navigator.pushNamed(context, LoginScreen.routeName),
      );
      return;
    }

    // Profesori i admin ne zakazuju časove
    if (user.role != "student") {
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: "Časove mogu da zakazuju samo učenici.",
        fct: () {},
      );
      return;
    }

    if (!context.mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SlotPickerSheet(teacher: teacher),
    );
  }

  @override
  State<SlotPickerSheet> createState() => _SlotPickerSheetState();
}

class _SlotPickerSheetState extends State<SlotPickerSheet> {
  static const List<String> _days = [
    "Pon", "Uto", "Sre", "Čet", "Pet", "Sub", "Ned"
  ];

  late final List<DateTime> _nextDays;
  int _selectedDay = 0;
  String? _selectedHour;
  late bool _isOnline;
  late String _subject;
  String _payment = "Lično";

  TeacherModel get t => widget.teacher;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _nextDays = List.generate(7, (i) => today.add(Duration(days: i)));
    // Ako profesor ne drži časove uživo, odmah je izabrano online
    _isOnline = !t.inPerson;
    _subject = t.subjects.first;
  }

  DateTime _slotDate(int dayIndex, String hour) {
    final parts = hour.split(':');
    return _nextDays[dayIndex].add(Duration(
      hours: int.parse(parts[0]),
      minutes: int.parse(parts[1]),
    ));
  }

  // Privremeno: neki termini su "zauzeti" kod drugih učenika
  bool _isMockTaken(int dayIndex, String hour) {
    final h = t.hours.indexOf(hour);
    return (dayIndex + h + t.name.length) % 4 == 0;
  }

  bool _isPast(int dayIndex, String hour) {
    return _slotDate(dayIndex, hour).isBefore(DateTime.now());
  }

    void _confirm(bool isFree) {
    final bookingsProvider =
        Provider.of<BookingsProvider>(context, listen: false);
    final user = Provider.of<UserProvider>(context, listen: false).getUser!;
    final messenger = ScaffoldMessenger.of(context);

    MyAppFunctions.showErrorOrWarningDialog(
      context: context,
      isError: false,
      subtitle: "Zakazati čas ($_subject) kod ${t.name} u $_selectedHour?",
      confirmText: "Zakaži",
      fct: () {
        bookingsProvider.addBooking(
          BookingModel(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            studentId: user.id,
            studentName: user.name,
            teacherId: t.id,
            teacherName: t.name,
            subject: _subject,
            date: _slotDate(_selectedDay, _selectedHour!),
            durationMinutes: 60,
            online: _isOnline,
            location: _isOnline ? null : t.city,
            price: isFree ? 0 : t.price,
            paymentMethod: isFree ? null : _payment,
            status: "Zakazan",
          ),
        );
        Navigator.pop(context);
        messenger.showSnackBar(
          const SnackBar(
            content: Text("Čas je zakazan. Vidi ga u „Moji časovi”."),
            backgroundColor: AppColors.textDark,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SubtitleTextWidget(
        label: text,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingsProvider = Provider.of<BookingsProvider>(context);
    final user = Provider.of<UserProvider>(context, listen: false).getUser!;
    // Besplatan je samo prvi čas ovog učenika kod ovog profesora
    final isFree = t.freeFirstLesson &&
        !bookingsProvider.hasBookedWith(studentId: user.id, teacherId: t.id);

    bool isDisabled(String hour) =>
        _isMockTaken(_selectedDay, hour) ||
        _isPast(_selectedDay, hour) ||
        bookingsProvider.isSlotTaken(t.id, _slotDate(_selectedDay, hour));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ručka na vrhu
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),

            const LabelTextWidget(label: "Zakazivanje časa"),
            const SizedBox(height: 4),
            TitleTextWidget(label: t.name, fontSize: 20),
            const SizedBox(height: 18),

            // Predmet (samo ako profesor predaje više predmeta)
            if (t.subjects.length > 1) ...[
              _sectionTitle("Predmet"),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: t.subjects
                    .map((s) => _OptionChip(
                          label: s,
                          selected: _subject == s,
                          onTap: () => setState(() => _subject = s),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 18),
            ],

            // Dani
            _sectionTitle("Izaberi dan"),
            SizedBox(
              height: 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _nextDays.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final d = _nextDays[index];
                  final selected = index == _selectedDay;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedDay = index;
                      _selectedHour = null;
                    }),
                    child: Container(
                      width: 54,
                      decoration: BoxDecoration(
                        color:
                            selected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              selected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _days[d.weekday - 1],
                            style: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "${d.day}",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Termini
            _sectionTitle("Slobodni termini"),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: t.hours.map((hour) {
                final disabled = isDisabled(hour);
                final selected = _selectedHour == hour;
                return GestureDetector(
                  onTap: disabled
                      ? null
                      : () => setState(() => _selectedHour = hour),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: disabled
                          ? AppColors.background
                          : selected
                              ? AppColors.primary
                              : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      hour,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: disabled
                            ? AppColors.border
                            : selected
                                ? Colors.white
                                : AppColors.textDark,
                        decoration:
                            disabled ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Način održavanja
            _sectionTitle("Način održavanja"),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (t.inPerson)
                  _OptionChip(
                    label: "Uživo",
                    icon: Icons.location_on_outlined,
                    selected: !_isOnline,
                    onTap: () => setState(() => _isOnline = false),
                  ),
                if (t.online)
                  _OptionChip(
                    label: "Online",
                    icon: Icons.videocam_outlined,
                    selected: _isOnline,
                    onTap: () => setState(() => _isOnline = true),
                  ),
              ],
            ),
            const SizedBox(height: 18),

            // Način plaćanja (ne treba za besplatan čas)
            if (!isFree) ...[
              _sectionTitle("Način plaćanja"),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _OptionChip(
                    label: "Lično",
                    icon: Icons.payments_outlined,
                    selected: _payment == "Lično",
                    onTap: () => setState(() => _payment = "Lično"),
                  ),
                  _OptionChip(
                    label: "PayPal",
                    icon: Icons.account_balance_wallet_outlined,
                    selected: _payment == "PayPal",
                    onTap: () => setState(() => _payment = "PayPal"),
                  ),
                ],
              ),
              const SizedBox(height: 18),
            ],
            const SizedBox(height: 2),

            // Cena i dugme
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SubtitleTextWidget(
                        label: isFree ? "Prvi čas kod profesora" : "Cena",
                        fontSize: 12,
                      ),
                      Text(
                        isFree ? "Besplatno" : "${t.price} RSD",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      _selectedHour == null ? null : () => _confirm(isFree),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.border,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 26, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Nastavi",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTint : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.primary : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected ? AppColors.onPrimaryTint : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}