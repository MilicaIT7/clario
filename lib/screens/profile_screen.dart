import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/models/user_model.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/providers/viewed_recently_provider.dart';
import 'package:clario/screens/auth/login.dart';
import 'package:clario/screens/bookings_screen.dart';
import 'package:clario/screens/inner_screen/materials_screen.dart';
import 'package:clario/screens/inner_screen/viewed_recently.dart';
import 'package:clario/screens/teacher/teacher_lessons_screen.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/title_text.dart';
import 'package:clario/screens/inner_screen/personal_data_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final bookingsProvider = Provider.of<BookingsProvider>(context);
    final user = userProvider.getUser;
    final isStudent = user?.role == "student";
    final isTeacher = user?.role == "teacher";

    final upcomingCount = bookingsProvider.upcomingFor(user?.id).length;
    final heldCount = bookingsProvider
        .pastFor(user?.id)
        .where((b) => b.status == "Održan")
        .length;
    final materialsCount = bookingsProvider.materialsFor(user?.id).length;

    void logout() {
      final viewedProvider =
          Provider.of<ViewedRecentlyProvider>(context, listen: false);
      MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        isError: false,
        subtitle: "Da li želiš da se odjaviš?",
        confirmText: "Odjavi se",
        fct: () {
          viewedProvider.clearViewed();
          userProvider.logout();
        },
      );
    }

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _ProfileHeader(
            user: user,
            hasStats: isStudent,
            onLogin: () => Navigator.pushNamed(context, LoginScreen.routeName),
          ),

          if (isStudent)
            Transform.translate(
              offset: const Offset(0, -28),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      _StatItem(value: upcomingCount, label: "zakazano"),
                      const _StatDivider(),
                      _StatItem(value: heldCount, label: "održano"),
                      const _StatDivider(),
                      _StatItem(value: materialsCount, label: "materijala"),
                    ],
                  ),
                ),
              ),
            ),
          SizedBox(height: isStudent ? 0 : 16),

          // Prva grupa
          _MenuGroup(
            children: [
              if (isStudent || isTeacher)
                _MenuItem(
                  icon: Icons.calendar_month_outlined,
                  text: "Moji časovi",
                  onTap: () => Navigator.pushNamed(
                    context,
                    isTeacher
                        ? TeacherLessonsScreen.routeName
                        : BookingsScreen.routeName,
                  ),
                ),
              if (isStudent)
                _MenuItem(
                  icon: Icons.menu_book_outlined,
                  text: "Nastavni materijali",
                  onTap: () =>
                      Navigator.pushNamed(context, MaterialsScreen.routeName),
                ),
              if (user == null || isStudent)
                _MenuItem(
                  icon: Icons.history_rounded,
                  text: "Nedavno pregledani",
                  onTap: () => Navigator.pushNamed(
                      context, ViewedRecentlyScreen.routeName),
                ),
            ],
          ),

          // Druga grupa (samo za prijavljene)
          if (user != null) ...[
            const SizedBox(height: 12),
            _MenuGroup(
              children: [
                _MenuItem(
                  icon: Icons.person_outline_rounded,
                  text: "Lični podaci",
                  onTap: () => Navigator.pushNamed(
                      context, PersonalDataScreen.routeName),
                ),
                _MenuItem(
                  icon: Icons.logout_rounded,
                  text: "Odjavi se",
                  danger: true,
                  showArrow: false,
                  onTap: logout,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.user,
    required this.hasStats,
    required this.onLogin,
  });

  final UserModel? user;
  final bool hasStats;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final u = user;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 36, 16, hasStats ? 48 : 28),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: AppColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 38,
              backgroundColor: Colors.white,
              backgroundImage:
                  u?.imageBytes != null ? MemoryImage(u!.imageBytes!) : null,
              child: u == null
                  ? const Icon(Icons.person_outline_rounded,
                      size: 36, color: AppColors.onPrimaryTint)
                  : u.imageBytes == null
                      ? Text(
                          u.initials,
                          style: const TextStyle(
                            fontSize: 24,
                            color: AppColors.onPrimaryTint,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
            ),
          ),
          const SizedBox(height: 12),
          TitleTextWidget(
            label: u == null ? "Dobrodošli" : u.name,
            fontSize: 22,
            color: Colors.white,
          ),
          const SizedBox(height: 4),
          Text(
            u == null
                ? "Prijavi se da zakazuješ časove"
                : "${u.email} · ${u.roleLabel}",
            style: const TextStyle(fontSize: 13, color: Colors.white),
          ),
          if (u == null) ...[
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.login_rounded),
              label: const Text(
                "Prijavi se",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            "$value",
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 30, color: AppColors.border);
  }
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final items = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) {
        items.add(const Divider(
          height: 1,
          indent: 52,
          color: AppColors.border,
        ));
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: items),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.text,
    required this.onTap,
    this.danger = false,
    this.showArrow = true,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final bool danger;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : AppColors.textDark;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon,
                size: 21, color: danger ? AppColors.error : AppColors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (showArrow)
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}