import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/screens/inner_screen/teacher_details.dart';
import 'package:clario/screens/search_screen.dart';
import 'package:clario/services/assets_manager.dart';
import 'package:clario/widgets/label_text.dart';
import 'package:clario/widgets/teachers/new_teacher_card.dart';
import 'package:clario/widgets/teachers/subject_rounded_widget.dart';
import 'package:clario/widgets/title_text.dart';
import 'package:clario/providers/viewed_recently_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late PageController _bannerController;
  Timer? _bannerTimer;
  int _bannerIndex = 0;

  final List<Map<String, dynamic>> banners = [
    {
      "title": "Prvi čas besplatan",
      "subtitle": "Kod profesora sa oznakom besplatnog časa",
      "icon": Icons.card_giftcard_rounded,
      "image": "${AssetsManager.imagePath}/banner_free.png",
      "bg": AppColors.primary,
      "fg": Colors.white,
    },
    {
      "title": "Uči od kuće",
      "subtitle": "Online časovi iz svih predmeta",
      "icon": Icons.laptop_mac_rounded,
      "image": "${AssetsManager.imagePath}/banner_online.png",
      "bg": AppColors.textDark,
      "fg": Colors.white,
    },
    {
      "title": "Spremi prijemni",
      "subtitle": "Pripreme za prijemni i kontrolne",
      "icon": Icons.auto_stories_outlined,
      "image": "${AssetsManager.imagePath}/banner_exam.png",
      "bg": AppColors.primaryTint,
      "fg": AppColors.onPrimaryTint,
    },
  ];

  // "label" se prikazuje, "value" mora da se poklapa sa predmetom profesora
  final List<Map<String, dynamic>> subjects = [
    {"label": "Matematika", "value": "Matematika", "icon": Icons.calculate_outlined},
    {"label": "Fizika", "value": "Fizika", "icon": Icons.bolt_outlined},
    {"label": "Engleski", "value": "Engleski jezik", "icon": Icons.translate_rounded},
    {"label": "Programiranje", "value": "Programiranje", "icon": Icons.code_rounded},
    {"label": "Hemija", "value": "Hemija", "icon": Icons.science_outlined},
    {"label": "Biologija", "value": "Biologija", "icon": Icons.eco_outlined},
    {"label": "Srpski", "value": "Srpski jezik", "icon": Icons.menu_book_outlined},
  ];

  @override
  void initState() {
    _bannerController = PageController(viewportFraction: 0.92);

    // Baner se sam pomera svake 4 sekunde
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_bannerController.hasClients) return;
      final next = (_bannerIndex + 1) % banners.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
    super.initState();
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teachersProvider = Provider.of<TeachersProvider>(context);
    final newTeachers = teachersProvider.newestTeachers.take(5).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Gornja traka
            Container(
              width: double.infinity,
              color: AppColors.textDark,
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: const Text(
                "Prvi čas kod novih profesora besplatan",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.background, fontSize: 12),
              ),
            ),

            // Naslov i pretraga
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LabelTextWidget(label: "Clario"),
                  const SizedBox(height: 4),
                  const TitleTextWidget(label: "Pronađi profesora", fontSize: 26),
                  const SizedBox(height: 14),
                  TextField(
                    readOnly: true,
                    onTap: () {
                      Navigator.pushNamed(context, SearchScreen.routeName);
                    },
                    decoration: const InputDecoration(
                      hintText: "Predmet ili ime profesora",
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Baner
            SizedBox(
              height: 140,
              child: PageView.builder(
                controller: _bannerController,
                itemCount: banners.length,
                onPageChanged: (index) {
                  setState(() => _bannerIndex = index);
                },
                itemBuilder: (context, index) {
                  final b = banners[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
                      decoration: BoxDecoration(
                        color: b["bg"],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TitleTextWidget(
                                  label: b["title"],
                                  fontSize: 22,
                                  color: b["fg"],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  b["subtitle"],
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: (b["fg"] as Color)
                                        .withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Ilustracija ako postoji, inače ikonica
                          SizedBox(
                            width: 100,
                            height: 100,
                            child: Image.asset(
                              b["image"],
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                b["icon"],
                                size: 56,
                                color:
                                    (b["fg"] as Color).withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Tačkice ispod banera
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(banners.length, (i) {
                final active = i == _bannerIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(6),
                  ),
                );
              }),
            ),
            const SizedBox(height: 22),

            // Predmeti
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: TitleTextWidget(label: "Predmeti", fontSize: 19),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 92,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: subjects.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final s = subjects[index];
                  return SubjectRoundedWidget(
                    name: s["label"],
                    icon: s["icon"],
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        SearchScreen.routeName,
                        arguments: s["value"],
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Novi profesori
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 4),
              child: Row(
                children: [
                  const Expanded(
                    child: TitleTextWidget(label: "Novi profesori", fontSize: 19),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, SearchScreen.routeName);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                    child: const Text("Vidi sve"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 150,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: newTeachers.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final t = newTeachers[index];
                  return NewTeacherCard(
                    name: t.name,
                    subject: t.subjects.first,
                    price: t.price,
                    freeFirstLesson: t.freeFirstLesson,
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
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}