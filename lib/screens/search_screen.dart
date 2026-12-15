import 'package:flutter/material.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/teachers/teacher_card.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/widgets/bookings/slot_picker_sheet.dart';
import 'package:clario/screens/inner_screen/teacher_details.dart';

class SearchScreen extends StatefulWidget {
  static const routeName = "/SearchScreen";
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController searchTextController;
  String searchText = "";

  final List<Map<String, dynamic>> teachers = [
    {
      "name": "Jelena Petrović",
      "subjects": ["Matematika", "Fizika"],
      "city": "Novi Sad",
      "price": 1500,
      "rating": 4.9,
      "lessons": 128,
      "free": true,
      "inPerson": true,
      "online": true,
      "hours": ["09:00", "11:00", "16:00", "17:30", "19:00"],
      "bio":
          "Profesorka matematike sa osam godina iskustva. Pomažem učenicima osnovne i srednje škole da savladaju gradivo i spreme se za prijemni ispit.",
    },
    {
      "name": "Marko Ilić",
      "subjects": ["Engleski jezik"],
      "city": "Beograd",
      "price": 1200,
      "rating": 4.7,
      "lessons": 86,
      "free": false,
      "inPerson": false,
      "online": true,
      "hours": ["08:00", "12:00", "18:00", "20:00", "21:00"],
      "bio":
          "Diplomirani anglista. Časove držim isključivo online, sa fokusom na konverzaciju i pripremu za IELTS i Cambridge ispite.",
    },
    {
      "name": "Ana Kovačević",
      "subjects": ["Programiranje", "Matematika"],
      "city": "Novi Sad",
      "price": 2000,
      "rating": 5.0,
      "lessons": 54,
      "free": true,
      "inPerson": true,
      "online": false,
      "hours": ["10:00", "14:00", "15:30"],
      "bio":
          "Softverska inženjerka. Učim studente osnovama programiranja u Javi i Pythonu, kroz praktične zadatke i male projekte.",
    },
    {
      "name": "Stefan Jović",
      "subjects": ["Hemija", "Biologija"],
      "city": "Niš",
      "price": 1300,
      "rating": 4.6,
      "lessons": 37,
      "free": false,
      "inPerson": true,
      "online": true,
      "hours": ["09:30", "13:00", "17:00", "18:30"],
      "bio":
          "Student medicine. Pomažem srednjoškolcima u pripremi za prijemni iz hemije i biologije, uz zbirke i testove iz prethodnih godina.",
    },
        {
      "name": "Milena Nikolić",
      "subjects": ["Srpski jezik", "Književnost"],
      "city": "Šabac",
      "price": 1100,
      "rating": 4.8,
      "lessons": 72,
      "free": false,
      "inPerson": true,
      "online": true,
      "hours": ["10:30", "15:00", "18:00"],
      "bio":
          "Profesorka srpskog jezika i književnosti. Pomažem u pisanju sastava, analizi lektire i pripremi za završni ispit i prijemni.",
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
                            inPerson: t["inPerson"],
                            online: t["online"],
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                TeacherDetailsScreen.routeName,
                                arguments: t,
                              );
                            },
                            onBook: () async {
                              await showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: AppColors.background,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(24),
                                  ),
                                ),
                                builder: (context) => SlotPickerSheet(
                                  teacherName: t["name"],
                                  price: t["price"],
                                  hours: List<String>.from(t["hours"]),
                                  inPerson: t["inPerson"],
                                  online: t["online"],
                                  freeFirstLesson: t["free"],
                                ),
                              );
                            },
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