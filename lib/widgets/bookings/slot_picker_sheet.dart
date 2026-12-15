import 'package:flutter/material.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/widgets/label_text.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/models/teacher_model.dart';

class SlotPickerSheet extends StatefulWidget {
  const SlotPickerSheet({
    super.key,
    required this.teacherName,
    required this.price,
    required this.hours,
    this.inPerson = true,
    this.online = false,
    this.freeFirstLesson = false,
  });

  final String teacherName;
  final int price;
  final List<String> hours; // satnice koje profesor nudi
  final bool inPerson; // drži časove uživo
  final bool online; // drži časove online
  final bool freeFirstLesson;

  // Otvara panel za zakazivanje za datog profesora
  static Future<void> show(BuildContext context, TeacherModel teacher) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SlotPickerSheet(
        teacherName: teacher.name,
        price: teacher.price,
        hours: teacher.hours,
        inPerson: teacher.inPerson,
        online: teacher.online,
        freeFirstLesson: teacher.freeFirstLesson,
      ),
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

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _nextDays = List.generate(7, (i) => today.add(Duration(days: i)));
    // Ako profesor ne drži časove uživo, odmah je izabrano online
    _isOnline = !widget.inPerson;
  }

  DateTime _slotDate(int dayIndex, String hour) {
    final parts = hour.split(':');
    return _nextDays[dayIndex].add(Duration(
      hours: int.parse(parts[0]),
      minutes: int.parse(parts[1]),
    ));
  }

  // Privremeno: neki termini su "zauzeti" (do commita sa modelima)
  bool _isTaken(int dayIndex, String hour) {
    final h = widget.hours.indexOf(hour);
    return (dayIndex + h + widget.teacherName.length) % 4 == 0;
  }

  bool _isPast(int dayIndex, String hour) {
    return _slotDate(dayIndex, hour).isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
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
            TitleTextWidget(label: widget.teacherName, fontSize: 20),
            const SizedBox(height: 18),

            // Dani
            const SubtitleTextWidget(
              label: "Izaberi dan",
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 8),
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
            const SubtitleTextWidget(
              label: "Slobodni termini",
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.hours.map((hour) {
                final disabled =
                    _isTaken(_selectedDay, hour) || _isPast(_selectedDay, hour);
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

            // Način održavanja – prikazuju se samo opcije koje profesor nudi
            const SubtitleTextWidget(
              label: "Način održavanja",
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (widget.inPerson)
                  _ModeChip(
                    label: "Uživo",
                    icon: Icons.location_on_outlined,
                    selected: !_isOnline,
                    onTap: () => setState(() => _isOnline = false),
                  ),
                if (widget.inPerson && widget.online)
                  const SizedBox(width: 8),
                if (widget.online)
                  _ModeChip(
                    label: "Online",
                    icon: Icons.videocam_outlined,
                    selected: _isOnline,
                    onTap: () => setState(() => _isOnline = true),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Cena i dugme
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SubtitleTextWidget(label: "Cena", fontSize: 12),
                      Text(
                        widget.freeFirstLesson
                            ? "Besplatno"
                            : "${widget.price} RSD",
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
                  onPressed: _selectedHour == null
                      ? null
                      : () {
                          MyAppFunctions.showErrorOrWarningDialog(
                            context: context,
                            isError: false,
                            subtitle:
                                "Zakazati čas kod ${widget.teacherName} u $_selectedHour?",
                            confirmText: "Zakaži",
                            fct: () => Navigator.pop(context),
                          );
                        },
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

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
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
            Icon(
              icon,
              size: 16,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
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