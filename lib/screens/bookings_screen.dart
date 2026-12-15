import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/models/booking_model.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/screens/search_screen.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/bookings/booking_card.dart';
import 'package:clario/widgets/empty_state.dart';

class BookingsScreen extends StatelessWidget {
  static const routeName = "/BookingsScreen";
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookingsProvider = Provider.of<BookingsProvider>(context);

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
              bookings: bookingsProvider.upcoming,
              canCancel: true,
              emptyState: EmptyStateWidget(
                icon: Icons.event_available_rounded,
                title: "Nemaš zakazanih časova",
                subtitle: "Pronađi profesora i zakaži prvi čas.",
                buttonText: "Pronađi profesora",
                onPressed: () {
                  Navigator.pushNamed(context, SearchScreen.routeName);
                },
              ),
            ),
            _BookingsList(
              bookings: bookingsProvider.past,
              canCancel: false,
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
  const _BookingsList({
    required this.bookings,
    required this.emptyState,
    required this.canCancel,
  });

  final List<BookingModel> bookings;
  final Widget emptyState;
  final bool canCancel;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) return emptyState;

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final b = bookings[index];
        return BookingCard(
          teacherName: b.teacherName,
          subject: b.subject,
          date: b.date,
          durationMinutes: b.durationMinutes,
          online: b.online,
          location: b.location,
          price: b.price,
          status: b.status,
          hasMaterial: b.materialUrl != null,
          onTap: () {},
          onCancel: !canCancel
              ? null
              : () {
                  final bookingsProvider =
                      Provider.of<BookingsProvider>(context, listen: false);
                  final messenger = ScaffoldMessenger.of(context);
                  MyAppFunctions.showErrorOrWarningDialog(
                    context: context,
                    isError: false,
                    subtitle: "Otkazati čas kod ${b.teacherName}?",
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
        );
      },
    );
  }
}