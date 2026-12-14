import 'package:flutter/material.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/teachers/teacher_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController searchTextController;
  String searchText = "";

  // Privremeni podaci (do commita sa modelima)
  final List<Map<String, dynamic>> teachers = [
    {
      "name": "Jelena Petrović",
      "subjects": ["Matematika", "Fizika"],
      "city": "Novi Sad",
      "price": 1500,
      "rating": 4.9,
      "lessons": 128,
      "free": true,
      "online": true,
    },
    {
      "name": "Marko Ilić",
      "subjects": ["Engleski jezik"],
      "city": "Beograd",
      "price": 1200,
      "rating": 4.7,
      "lessons": 86,
      "free": false,
      "online": true,
    },
    {
      "name": "Ana Kovačević",
      "subjects": ["Programiranje", "Matematika"],
      "city": "Novi Sad",
      "price": 2000,
      "rating": 5.0,
      "lessons": 54,
      "free": true,
      "online": false,
    },
    {
      "name": "Stefan Jović",
      "subjects": ["Hemija", "Biologija"],
      "city": "Niš",
      "price": 1300,
      "rating": 4.6,
      "lessons": 37,
      "free": false,
      "online": true,
    },
  ];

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
    final query = searchText.toLowerCase();
    final results = teachers.where((t) {
      final name = (t["name"] as String).toLowerCase();
      final subjects =
          (t["subjects"] as List<String>).join(" ").toLowerCase();
      return name.contains(query) || subjects.contains(query);
    }).toList();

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
                            name: t["name"],
                            subjects: t["subjects"],
                            city: t["city"],
                            price: t["price"],
                            rating: t["rating"],
                            lessonsCount: t["lessons"],
                            freeFirstLesson: t["free"],
                            online: t["online"],
                            onTap: () {},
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