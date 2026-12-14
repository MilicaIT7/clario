import 'package:flutter/material.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/widgets/bookings/booking_card.dart';
import 'package:clario/widgets/empty_state.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Privremeni podaci (do commita sa modelima)
    final upcoming = [
      BookingCard(
        teacherName: "Jelena Petrović",
        subject: "Matematika",
        date: today.add(const Duration(days: 1, hours: 17)),
        durationMinutes: 60,
        online: false,
        location: "Bulevar oslobođenja 45, Novi Sad",
        price: 0,
        status: "Zakazan",
        onTap: () {},
      ),
      BookingCard(
        teacherName: "Marko Ilić",
        subject: "Engleski jezik",
        date: today.add(const Duration(days: 3, hours: 18, minutes: 30)),
        durationMinutes: 45,
        online: true,
        price: 1200,
        status: "Zakazan",
        onTap: () {},
      ),
    ];

    final past = [
      BookingCard(
        teacherName: "Ana Kovačević",
        subject: "Programiranje",
        date: today.subtract(const Duration(days: 4)).add(
              const Duration(hours: 16),
            ),
        durationMinutes: 90,
        online: true,
        price: 2000,
        status: "Održan",
        hasMaterial: true,
        onTap: () {},
      ),
      BookingCard(
        teacherName: "Stefan Jović",
        subject: "Hemija",
        date: today.subtract(const Duration(days: 9)).add(
              const Duration(hours: 12),
            ),
        durationMinutes: 60,
        online: false,
        location: "Obrenićeva 10, Niš",
        price: 1300,
        status: "Otkazan",
        onTap: () {},
      ),
    ];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Moji časovi"),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.label,
            dividerColor: AppColors.border,
            labelStyle: TextStyle(fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: "Predstojeći"),
              Tab(text: "Prethodni"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BookingsList(
              items: upcoming,
              emptyState: const EmptyStateWidget(
                icon: Icons.event_available_rounded,
                title: "Nemaš zakazanih časova",
                subtitle: "Pronađi profesora i zakaži prvi čas.",
                buttonText: "Pronađi profesora",
              ),
            ),
            _BookingsList(
              items: past,
              emptyState: const EmptyStateWidget(
                icon: Icons.history_rounded,
                title: "Još nema prethodnih časova",
                subtitle: "Ovde će se pojaviti održani časovi.",
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingsList extends StatelessWidget {
  const _BookingsList({required this.items, required this.emptyState});

  final List<Widget> items;
  final Widget emptyState;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return emptyState;

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) => items[index],
    );
  }
}