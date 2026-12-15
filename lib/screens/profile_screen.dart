import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/models/user_model.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/screens/auth/login.dart';
import 'package:clario/screens/inner_screen/viewed_recently.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/label_text.dart';
import 'package:clario/widgets/profile_menu_tile.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';
import 'package:clario/screens/bookings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.getUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Profil")),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // Neprijavljen korisnik
          if (user == null)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleTextWidget(
                    label: "Prijavi se da zakažeš časove",
                    fontSize: 18,
                    color: AppColors.onPrimaryTint,
                  ),
                  SizedBox(height: 4),
                  SubtitleTextWidget(
                    label: "Pregled profesora je dostupan i bez naloga.",
                    fontSize: 13,
                    color: AppColors.onPrimaryTint,
                  ),
                ],
              ),
            ),

          // Prijavljen korisnik
          if (user != null) _UserCard(user: user),
          const SizedBox(height: 24),

          // Moje
          const LabelTextWidget(label: "Moje"),
          const SizedBox(height: 6),
          if (user != null)
            ProfileMenuTile(
              icon: Icons.calendar_month_outlined,
              text: "Moji časovi",
              function: () {
                Navigator.pushNamed(context, BookingsScreen.routeName);
              },
            ),
          if (user == null || user.role == "student")
            ProfileMenuTile(
              icon: Icons.history_rounded,
              text: "Nedavno pregledani",
              function: () {
                Navigator.pushNamed(context, ViewedRecentlyScreen.routeName);
              },
            ),
          if (user != null)
            ProfileMenuTile(
              icon: Icons.menu_book_outlined,
              text: "Nastavni materijali",
              function: () {},
            ),

          // Podešavanja (samo za prijavljene)
          if (user != null) ...[
            const SizedBox(height: 12),
            const Divider(color: AppColors.border),
            const SizedBox(height: 12),
            const LabelTextWidget(label: "Podešavanja"),
            const SizedBox(height: 6),
            ProfileMenuTile(
              icon: Icons.person_outline_rounded,
              text: "Lični podaci",
              function: () {},
            ),
          ],
          const SizedBox(height: 24),

          // Prijava / odjava
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                if (user == null) {
                  Navigator.pushNamed(context, LoginScreen.routeName);
                } else {
                  MyAppFunctions.showErrorOrWarningDialog(
                    context: context,
                    isError: false,
                    subtitle: "Da li želiš da se odjaviš?",
                    confirmText: "Odjavi se",
                    fct: () => userProvider.logout(),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(
                user == null ? Icons.login_rounded : Icons.logout_rounded,
              ),
              label: Text(
                user == null ? "Prijava" : "Odjava",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primaryTint,
            backgroundImage:
                user.imageBytes != null ? MemoryImage(user.imageBytes!) : null,
            child: user.imageBytes == null
                ? Text(
                    user.initials,
                    style: const TextStyle(
                      color: AppColors.onPrimaryTint,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleTextWidget(label: user.name, fontSize: 18, maxLines: 1),
                const SizedBox(height: 2),
                SubtitleTextWidget(
                  label: user.email,
                  fontSize: 13,
                  maxLines: 1,
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user.roleLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.onPrimaryTint,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}