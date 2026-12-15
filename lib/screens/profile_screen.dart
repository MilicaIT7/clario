import 'package:flutter/material.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/screens/auth/login.dart';
import 'package:clario/widgets/label_text.dart';
import 'package:clario/widgets/profile_menu_tile.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';
import 'package:clario/screens/inner_screen/viewed_recently.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil")),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          const Visibility(
            visible: false,
            child: Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: TitleTextWidget(
                label: "Prijavi se da zakažeš časove",
                fontSize: 17,
              ),
            ),
          ),

          // Kartica korisnika
          Visibility(
            visible: true,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primaryTint,
                    child: Text(
                      "MG",
                      style: TextStyle(
                        color: AppColors.onPrimaryTint,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TitleTextWidget(
                          label: "Milica Grujić",
                          fontSize: 18,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 2),
                        const SubtitleTextWidget(
                          label: "milicagrujic2574@gmail.com",
                          fontSize: 13,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryTint,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "Učenik",
                            style: TextStyle(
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
            ),
          ),
          const SizedBox(height: 24),

          // Moje
          const LabelTextWidget(label: "Moje"),
          const SizedBox(height: 6),
          ProfileMenuTile(
            icon: Icons.calendar_month_outlined,
            text: "Moji časovi",
            function: () {},
          ),
          ProfileMenuTile(
            icon: Icons.history_rounded,
            text: "Nedavno pregledani",
            function: () {
              Navigator.pushNamed(context, ViewedRecentlyScreen.routeName);
            },
          ),
          ProfileMenuTile(
            icon: Icons.menu_book_outlined,
            text: "Nastavni materijali",
            function: () {},
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border),
          const SizedBox(height: 12),

          // Podešavanja
          const LabelTextWidget(label: "Podešavanja"),
          const SizedBox(height: 6),
          ProfileMenuTile(
            icon: Icons.person_outline_rounded,
            text: "Lični podaci",
            function: () {},
          ),
          const SizedBox(height: 24),

          // Dugme za prijavu
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, LoginScreen.routeName);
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
              icon: const Icon(Icons.login_rounded),
              label: const Text(
                "Prijava",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}