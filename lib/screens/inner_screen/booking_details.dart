import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/models/booking_model.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/providers/viewed_recently_provider.dart';
import 'package:clario/screens/inner_screen/teacher_details.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/empty_state.dart';
import 'package:clario/widgets/label_text.dart';
import 'package:clario/widgets/title_text.dart';

class BookingDetailsScreen extends StatelessWidget {
  static const routeName = "/BookingDetailsScreen";
  const BookingDetailsScreen({super.key});

  static const List<String> _days = [
    "Ponedeljak", "Utorak", "Sreda", "Četvrtak", "Petak", "Subota", "Nedelja"
  ];

  String _two(int n) => n.toString().padLeft(2, '0');

  String _dateText(DateTime d) =>
      "${_days[d.weekday - 1]}, ${_two(d.day)}.${_two(d.month)}.${d.year}.";

  String _timeText(BookingModel b) {
    final end = b.date.add(Duration(minutes: b.durationMinutes));
    return "${_two(b.date.hour)}:${_two(b.date.minute)} – ${_two(end.hour)}:${_two(end.minute)}";
  }

  String _paymentText(BookingModel b) {
    if (b.price == 0) return "Besplatan čas";
    if (b.paymentMethod == "PayPal") return "${b.price} RSD · PayPal";
    return "${b.price} RSD · plaćanje lično na času";
  }

  Future<void> _openLink(BuildContext context, String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: "Link nije moguće otvoriti.",
        fct: () {},
      );
    }
  }

  // Dijalog za unos linka (materijal ili online čas)
  Future<void> _editLinkDialog({
    required BuildContext context,
    required String title,
    required String hint,
    String? initial,
    required void Function(String? url) onSave,
  }) async {
    final controller = TextEditingController(text: initial ?? "");
    String? error;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: TitleTextWidget(label: title, fontSize: 20),
          content: TextField(
            controller: controller,
            autofocus: true,
            onChanged: (_) {
              if (error != null) setDialogState(() => error = null);
            },
            decoration: InputDecoration(
              hintText: hint,
              errorText: error,
              prefixIcon: const Icon(Icons.link_rounded),
            ),
          ),
          actions: [
            if (initial != null)
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onSave(null);
                },
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: const Text("Ukloni"),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
              child: const Text("Otkaži"),
            ),
            ElevatedButton(
              onPressed: () {
                final v = controller.text.trim();
                if (!(v.startsWith("http://") || v.startsWith("https://"))) {
                  setDialogState(
                      () => error = "Link mora da počinje sa https://");
                  return;
                }
                Navigator.pop(ctx);
                onSave(v);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text("Sačuvaj"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingId = ModalRoute.of(context)!.settings.arguments as String;
    final bookingsProvider = Provider.of<BookingsProvider>(context);
    final user = Provider.of<UserProvider>(context).getUser;
    final b = bookingsProvider.findById(bookingId);

    if (b == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateWidget(
          icon: Icons.event_busy_outlined,
          title: "Čas nije pronađen",
          subtitle: "Možda je uklonjen.",
        ),
      );
    }

    final isTeacherView = user?.role == "teacher";
    final now = DateTime.now();
    final isUpcoming = b.status == "Zakazan" && b.date.isAfter(now);
    final isCancelled = b.status == "Otkazan";
    // Materijal se dodaje posle održanog časa
    final canAddMaterial = !isCancelled && b.date.isBefore(now);

    return Scaffold(
      appBar: AppBar(title: const Text("Detalji časa")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Zaglavlje
          _StatusChip(status: b.status),
          const SizedBox(height: 10),
          TitleTextWidget(label: b.subject, fontSize: 26),
          const SizedBox(height: 4),
          if (isTeacherView)
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: "sa učenikom ",
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  TextSpan(
                    text: b.studentName,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              style: const TextStyle(fontSize: 15),
            )
          else
            GestureDetector(
              onTap: () {
                Provider.of<ViewedRecentlyProvider>(context, listen: false)
                    .addViewedTeacher(teacherId: b.teacherId);
                Navigator.pushNamed(
                  context,
                  TeacherDetailsScreen.routeName,
                  arguments: b.teacherId,
                );
              },
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: "kod ",
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    TextSpan(
                      text: b.teacherName,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                style: const TextStyle(fontSize: 15),
              ),
            ),
          const SizedBox(height: 22),

          // Termin
          _InfoCard(
            title: "Termin",
            children: [
              _InfoRow(
                icon: Icons.calendar_today_rounded,
                text: _dateText(b.date),
              ),
              _InfoRow(
                icon: Icons.schedule_rounded,
                text: "${_timeText(b)} (${b.durationMinutes} min)",
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Mesto / online
          _InfoCard(
            title: b.online ? "Online čas" : "Mesto održavanja",
            children: [
              if (!b.online) ...[
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  text: b.location ?? "Adresa po dogovoru",
                ),
                const SizedBox(height: 4),
                _ActionButton(
                  icon: Icons.map_outlined,
                  label: "Otvori u mapama",
                  onPressed: () => _openLink(
                    context,
                    "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(b.location ?? "")}",
                  ),
                ),
              ],
              if (b.online) ...[
                if (b.meetingUrl != null)
                  _InfoRow(
                    icon: Icons.videocam_outlined,
                    text: b.meetingUrl!,
                  )
                else
                  _InfoRow(
                    icon: Icons.videocam_outlined,
                    text: isTeacherView
                        ? "Link za čas još nije dodat."
                        : "Profesor će dodati link pre početka časa.",
                  ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (b.meetingUrl != null)
                      _ActionButton(
                        icon: Icons.video_call_outlined,
                        label:
                            isTeacherView ? "Otvori link" : "Pridruži se času",
                        onPressed: () => _openLink(context, b.meetingUrl!),
                      ),
                    if (isTeacherView && !isCancelled)
                      _ActionButton(
                        icon: b.meetingUrl == null
                            ? Icons.add_link_rounded
                            : Icons.edit_outlined,
                        label:
                            b.meetingUrl == null ? "Dodaj link" : "Izmeni link",
                        onPressed: () => _editLinkDialog(
                          context: context,
                          title: "Link za online čas",
                          hint: "https://meet.google.com/...",
                          initial: b.meetingUrl,
                          onSave: (url) =>
                              bookingsProvider.setMeetingUrl(b.id, url),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Plaćanje
          _InfoCard(
            title: "Plaćanje",
            children: [
              _InfoRow(
                icon: Icons.payments_outlined,
                text: _paymentText(b),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Materijal
          _InfoCard(
            title: "Nastavni materijal",
            children: [
              if (b.materialUrl != null) ...[
                _InfoRow(
                  icon: Icons.attach_file_rounded,
                  text: isTeacherView
                      ? b.materialUrl!
                      : "Profesor je podelio materijal sa ovog časa.",
                ),
                const SizedBox(height: 4),
              ] else
                _InfoRow(
                  icon: Icons.attach_file_rounded,
                  text: isCancelled
                      ? "Čas je otkazan."
                      : canAddMaterial
                          ? (isTeacherView
                              ? "Materijal sa ovog časa još nije podeljen."
                              : "Profesor još nije dodao materijal.")
                          : "Materijal se deli posle održanog časa.",
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (b.materialUrl != null)
                    _ActionButton(
                      icon: Icons.open_in_new_rounded,
                      label: "Otvori materijal",
                      onPressed: () => _openLink(context, b.materialUrl!),
                    ),
                  if (isTeacherView && canAddMaterial)
                    _ActionButton(
                      icon: b.materialUrl == null
                          ? Icons.add_rounded
                          : Icons.edit_outlined,
                      label: b.materialUrl == null
                          ? "Dodaj materijal"
                          : "Izmeni materijal",
                      onPressed: () => _editLinkDialog(
                        context: context,
                        title: "Link ka materijalu",
                        hint: "https://docs.google.com/...",
                        initial: b.materialUrl,
                        onSave: (url) =>
                            bookingsProvider.setMaterial(b.id, url),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Otkazivanje
          if (isUpcoming) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  final messenger = ScaffoldMessenger.of(context);
                  MyAppFunctions.showErrorOrWarningDialog(
                    context: context,
                    isError: false,
                    subtitle: isTeacherView
                        ? "Otkazati čas sa učenikom ${b.studentName}?"
                        : "Otkazati čas kod ${b.teacherName}?",
                    confirmText: "Otkaži čas",
                    fct: () {
                      bookingsProvider.cancelBooking(b.id);
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text("Čas je otkazan."),
                          backgroundColor: AppColors.textDark,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.close_rounded),
                label: const Text(
                  "Otkaži čas",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case "Održan":
        bg = const Color(0xFFE6F0E9);
        fg = const Color(0xFF3F6B4E);
        break;
      case "Otkazan":
        bg = const Color(0xFFF6E3E1);
        fg = const Color(0xFF9A3B33);
        break;
      default:
        bg = AppColors.primaryTint;
        fg = AppColors.onPrimaryTint;
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabelTextWidget(label: title),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textDark,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        backgroundColor: AppColors.primaryTint,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}