import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/screens/inner_screen/teacher_details.dart';
import 'package:clario/widgets/bookings/slot_picker_sheet.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/teachers/teacher_card.dart';

class SearchScreen extends StatefulWidget {
  static const routeName = "/SearchScreen";
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController searchTextController;
  String searchText = "";

  @override
  void initState() {
    searchTextController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    searchTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teachersProvider = Provider.of<TeachersProvider>(context);
    final results = teachersProvider.searchQuery(searchText);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text("Pretraga")),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              TextField(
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
              const SizedBox(height: 16),
              Expanded(
                child: results.isEmpty
                    ? const Center(
                        child: SubtitleTextWidget(
                          label: "Nema profesora za ovu pretragu",
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: results.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final t = results[index];
                          return TeacherCard(
                            name: t.name,
                            subjects: t.subjects,
                            city: t.city,
                            price: t.price,
                            rating: t.rating,
                            lessonsCount: t.lessonsCount,
                            freeFirstLesson: t.freeFirstLesson,
                            inPerson: t.inPerson,
                            online: t.online,
                            onTap: () {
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
      ),
    );
  }
}