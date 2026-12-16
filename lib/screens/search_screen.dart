import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/screens/inner_screen/teacher_details.dart';
import 'package:clario/widgets/bookings/slot_picker_sheet.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/teachers/teacher_card.dart';
import 'package:clario/providers/viewed_recently_provider.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/user_provider.dart';

class SearchScreen extends StatefulWidget {
  static const routeName = "/SearchScreen";
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController searchTextController;
  String searchText = "";

  String? _selectedSubject;
  String? _selectedCity;
  bool _onlyOnline = false;
  bool _argsRead = false;

  @override
  void initState() {
    searchTextController = TextEditingController();
    super.initState();
  }

  @override
  void didChangeDependencies() {
    if (!_argsRead) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String) _selectedSubject = args;
      _argsRead = true;
    }
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    searchTextController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _selectedSubject != null || _selectedCity != null || _onlyOnline;

  void _resetFilters() {
    setState(() {
      _selectedSubject = null;
      _selectedCity = null;
      _onlyOnline = false;
    });
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 15,
              color: selected ? Colors.white : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
          ],
          Text(label),
        ],
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        fontSize: 13,
        color: selected ? Colors.white : AppColors.textDark,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teachersProvider = Provider.of<TeachersProvider>(context);
    final userId = Provider.of<UserProvider>(context).getUser?.id;
    final bookingsProvider = Provider.of<BookingsProvider>(context);
    final subjects = teachersProvider.allSubjects;
    final cities = teachersProvider.allCities;
    final results = teachersProvider.filterTeachers(
      query: searchText,
      subject: _selectedSubject,
      city: _selectedCity,
      onlyOnline: _onlyOnline,
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text("Pretraga")),
        body: Column(
          children: [
            // Polje za pretragu
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: TextField(
                controller: searchTextController,
                decoration: InputDecoration(
                  hintText: "Predmet ili ime profesora",
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchText.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            searchTextController.clear();
                            FocusScope.of(context).unfocus();
                            setState(() => searchText = "");
                          },
                        ),
                ),
                onChanged: (value) {
                  setState(() => searchText = value);
                },
              ),
            ),

            // Filter: predmeti
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: subjects.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _chip(
                      label: "Svi predmeti",
                      selected: _selectedSubject == null,
                      onTap: () => setState(() => _selectedSubject = null),
                    );
                  }
                  final s = subjects[index - 1];
                  return _chip(
                    label: s,
                    selected: _selectedSubject == s,
                    onTap: () => setState(() {
                      _selectedSubject = _selectedSubject == s ? null : s;
                    }),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Filter: gradovi i online
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: cities.length + 2,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _chip(
                      label: "Online",
                      icon: Icons.videocam_outlined,
                      selected: _onlyOnline,
                      onTap: () => setState(() => _onlyOnline = !_onlyOnline),
                    );
                  }
                  if (index == 1) {
                    return _chip(
                      label: "Svi gradovi",
                      icon: Icons.location_on_outlined,
                      selected: _selectedCity == null,
                      onTap: () => setState(() => _selectedCity = null),
                    );
                  }
                  final c = cities[index - 2];
                  return _chip(
                    label: c,
                    selected: _selectedCity == c,
                    onTap: () => setState(() {
                      _selectedCity = _selectedCity == c ? null : c;
                    }),
                  );
                },
              ),
            ),

            // Broj rezultata i poništavanje
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 0),
              child: Row(
                children: [
                  SubtitleTextWidget(
                    label: results.length == 1
                        ? "Pronađen 1 profesor"
                        : "Pronađeno profesora: ${results.length}",
                    fontSize: 13,
                  ),
                  const Spacer(),
                  if (_hasFilters)
                    TextButton(
                      onPressed: _resetFilters,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                      ),
                      child: const Text("Poništi filtere"),
                    ),
                ],
              ),
            ),

            // Lista
            Expanded(
              child: results.isEmpty
                  ? const Center(
                      child: SubtitleTextWidget(
                        label: "Nema profesora za izabrane filtere",
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final t = results[index];
                        return TeacherCard(
                          name: t.name,
                          subjects: t.subjects,
                          city: t.city,
                          price: t.price,
                          rating: t.rating,
                          lessonsCount: t.lessonsCount,
                          freeFirstLesson: bookingsProvider.isFreeFirstFor(
                            teacherOffersFree: t.freeFirstLesson,
                            teacherId: t.id,
                            studentId: userId,
                          ),
                          inPerson: t.inPerson,
                          online: t.online,
                          onTap: () {
                            Provider.of<ViewedRecentlyProvider>(context,
                                    listen: false)
                                .addViewedTeacher(teacherId: t.id);
                            Navigator.pushNamed(
                              context,
                              TeacherDetailsScreen.routeName,
                              arguments: t.id,
                            );
                          },
                          onBook: () => SlotPickerSheet.show(context, t),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}