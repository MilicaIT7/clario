import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/screens/bookings_screen.dart';
import 'package:clario/screens/home_screen.dart';
import 'package:clario/screens/profile_screen.dart';
import 'package:clario/screens/search_screen.dart';
import 'package:clario/screens/teacher/teacher_home_screen.dart';
import 'package:clario/screens/teacher/teacher_lessons_screen.dart';
import 'package:clario/screens/teacher/teacher_offer_screen.dart';
import 'package:clario/screens/admin/admin_offers_screen.dart';
import 'package:clario/screens/admin/admin_slots_screen.dart';
import 'package:clario/screens/admin/admin_users_screen.dart';

class _Tab {
  const _Tab(this.label, this.icon, this.selectedIcon, this.screen);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;
}

class RootScreen extends StatefulWidget {
  static const routeName = "/RootScreen";
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int currentScreen = 0;
  String? _lastRole;

  List<_Tab> _tabsFor(String? role) {
    // Administrator
    if (role == "admin") {
      return const [
        _Tab("Korisnici", Icons.people_outline_rounded, Icons.people_rounded,
            AdminUsersScreen()),
        _Tab("Ponude", Icons.co_present_outlined, Icons.co_present_rounded,
            AdminOffersScreen()),
        _Tab("Termini", Icons.schedule_outlined, Icons.schedule_rounded,
            AdminSlotsScreen()),
        _Tab("Profil", Icons.person_outline_rounded, Icons.person_rounded,
            ProfileScreen()),
      ];
    }
    // Profesor
    if (role == "teacher") {
      return [
        _Tab(
          "Početna",
          Icons.home_outlined,
          Icons.home_rounded,
          TeacherHomeScreen(
            onOpenOffer: () => setState(() => currentScreen = 2),
          ),
        ),
        const _Tab("Časovi", Icons.calendar_month_outlined,
            Icons.calendar_month_rounded, TeacherLessonsScreen()),
        const _Tab("Ponuda", Icons.co_present_outlined,
            Icons.co_present_rounded, TeacherOfferScreen()),
        const _Tab("Profil", Icons.person_outline_rounded,
            Icons.person_rounded, ProfileScreen()),
      ];
    }
    // Učenik i gost
    return const [
      _Tab("Početna", Icons.home_outlined, Icons.home_rounded, HomeScreen()),
      _Tab("Pretraga", Icons.search_outlined, Icons.search_rounded,
          SearchScreen()),
      _Tab("Časovi", Icons.calendar_month_outlined,
          Icons.calendar_month_rounded, BookingsScreen()),
      _Tab("Profil", Icons.person_outline_rounded, Icons.person_rounded,
          ProfileScreen()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final role = Provider.of<UserProvider>(context).getUser?.role;
    final tabs = _tabsFor(role);

    // Kad se promeni uloga (prijava/odjava), vrati se na početnu
    if (role != _lastRole) {
      currentScreen = 0;
      _lastRole = role;
    }

    return Scaffold(
      body: IndexedStack(
        key: ValueKey(role),
        index: currentScreen,
        children: tabs.map((t) => t.screen).toList(),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 64,
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.textDark,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppColors.textDark.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(tabs.length, (i) {
              final tab = tabs[i];
              return _NavItem(
                label: tab.label,
                icon: tab.icon,
                selectedIcon: tab.selectedIcon,
                selected: currentScreen == i,
                onTap: () => setState(() => currentScreen = i),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: selected
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 9)
            : const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? selectedIcon : icon,
              size: 22,
              color: selected ? Colors.white : const Color(0xFFC9AEB8),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}