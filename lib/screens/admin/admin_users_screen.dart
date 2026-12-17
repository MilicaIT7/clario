import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/models/user_model.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/services/my_app_functions.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _filter = "all"; // "all", "student", "teacher"

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final me = userProvider.getUser;
    final users = userProvider.allUsers
        .where((u) => u.role != "admin")
        .where((u) => _filter == "all" || u.role == _filter)
        .toList();

    Widget chip(String value, String label) {
      final selected = _filter == value;
      return ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _filter = value),
        showCheckmark: false,
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.textDark,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Korisnici")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                chip("all", "Svi"),
                const SizedBox(width: 8),
                chip("student", "Učenici"),
                const SizedBox(width: 8),
                chip("teacher", "Profesori"),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount: users.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _UserTile(
                user: users[index],
                isMe: users[index].id == me?.id,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({required this.user, required this.isMe});
  final UserModel user;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final teachersProvider =
        Provider.of<TeachersProvider>(context, listen: false);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor:
                user.active ? AppColors.primaryTint : AppColors.border,
            backgroundImage:
                user.imageBytes != null ? MemoryImage(user.imageBytes!) : null,
            child: user.imageBytes == null
                ? Text(
                    user.initials,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.onPrimaryTint,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color:
                        user.active ? AppColors.textDark : AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    _Tag(text: user.roleLabel),
                    if (!user.active)
                      const _Tag(text: "Deaktiviran", danger: true),
                  ],
                ),
              ],
            ),
          ),
          if (!isMe)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded,
                  color: AppColors.textMuted),
              color: AppColors.surface,
              onSelected: (value) {
                if (value == "toggle") {
                  userProvider.setActive(user.id, !user.active);
                } else if (value == "delete") {
                  MyAppFunctions.showErrorOrWarningDialog(
                    context: context,
                    isError: false,
                    subtitle: "Obrisati nalog korisnika ${user.name}?",
                    confirmText: "Obriši",
                    fct: () {
                      if (user.teacherId != null) {
                        teachersProvider.removeTeacher(user.teacherId!);
                      }
                      userProvider.deleteUser(user.id);
                    },
                  );
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: "toggle",
                  child: Text(user.active ? "Deaktiviraj" : "Aktiviraj"),
                ),
                const PopupMenuItem(
                  value: "delete",
                  child: Text(
                    "Obriši nalog",
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, this.danger = false});
  final String text;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: danger ? const Color(0xFFF6E3E1) : AppColors.primaryTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: danger ? const Color(0xFF9A3B33) : AppColors.onPrimaryTint,
        ),
      ),
    );
  }
}