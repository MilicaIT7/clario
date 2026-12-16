import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/models/booking_model.dart';
import 'package:clario/providers/bookings_provider.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/providers/viewed_recently_provider.dart';
import 'package:clario/screens/bookings_screen.dart';
import 'package:clario/screens/inner_screen/teacher_details.dart';
import 'package:clario/screens/search_screen.dart';
import 'package:clario/services/assets_manager.dart';
import 'package:clario/widgets/teachers/subject_rounded_widget.dart';
import 'package:clario/widgets/teachers/teacher_list_tile.dart';
import 'package:clario/widgets/title_text.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late PageController _bannerController;
  Timer? _bannerTimer;
  int _bannerIndex = 0;
  int _bannerCount = 3;

  final List<Map<String, dynamic>> banners = [
    {
      "title": "Prvi čas besplatan",
      "subtitle": "Kod profesora sa oznakom besplatnog časa",
      "icon": Icons.card_giftcard_rounded,
      "image": "${AssetsManager.imagePath}/banner_free.png",
      "bg": AppColors.primary,
      "fg": Colors.white,
      "guestOnly": true,
    },
    {
      "title": "Uči od kuće",
      "subtitle": "Online časovi iz svih predmeta",
      "icon": Icons.laptop_mac_rounded,
      "image": "${AssetsManager.imagePath}/banner_online.png",
      "bg": AppColors.textDark,
      "fg": Colors.white,
      "guestOnly": false,
    },
    {
      "title": "Spremi prijemni",
      "subtitle": "Pripreme za prijemni i kontrolne",
      "icon": Icons.auto_stories_outlined,
      "image": "${AssetsManager.imagePath}/banner_exam.png",
      "bg": AppColors.primaryTint,
      "fg": AppColors.onPrimaryTint,
      "guestOnly": false,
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
      if (!_bannerController.hasClients || _bannerCount < 2) return;
      final next = (_bannerIndex + 1) % _bannerCount;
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

  String _two(int n) => n.toString().padLeft(2, '0');

  String _lessonWhen(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = day.difference(today).inDays;
    final time = "${_two(d.hour)}:${_two(d.minute)}";
    if (diff == 0) return "Danas, $time";
    if (diff == 1) return "Sutra, $time";
    const days = ["Pon", "Uto", "Sre", "Čet", "Pet", "Sub", "Ned"];
    return "${days[d.weekday - 1]} ${_two(d.day)}.${_two(d.month)}., $time";
  }

  void _openTeacher(String teacherId) {
    Provider.of<ViewedRecentlyProvider>(context, listen: false)
        .addViewedTeacher(teacherId: teacherId);
    Navigator.pushNamed(
      context,
      TeacherDetailsScreen.routeName,
      arguments: teacherId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).getUser;
    final bookingsProvider = Provider.of<BookingsProvider>(context);
    final teachersProvider = Provider.of<TeachersProvider>(context);

    final isStudent = user?.role == "student";
    final upcoming = bookingsProvider.upcomingFor(user?.id);
    final BookingModel? nextLesson =
        isStudent && upcoming.isNotEmpty ? upcoming.first : null;

    // Gost vidi sva 3 banera, prijavljeni bez "Prvi čas besplatan"
    final visibleBanners = user == null
        ? banners
        : banners.where((b) => b["guestOnly"] != true).toList();
    _bannerCount = visibleBanners.length;
    if (_bannerIndex >= _bannerCount) _bannerIndex = 0;

    final recommended = teachersProvider.topRated.take(4).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // Pozdrav
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user == null ? "Dobrodošli u" : "Zdravo,",
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textMuted,
                          ),
                        ),
                        TitleTextWidget(
                          label: user == null
                              ? "Clario"
                              : user.name.split(' ').first,
                          fontSize: 26,
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primaryTint,
                    backgroundImage: user?.imageBytes != null
                        ? MemoryImage(user!.imageBytes!)
                        : null,
                    child: user == null
                        ? const Icon(Icons.person_outline_rounded,
                            color: AppColors.onPrimaryTint)
                        : user.imageBytes == null
                            ? Text(
                                user.initials,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.onPrimaryTint,
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Sledeći čas (samo za učenika)
            if (isStudent)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: nextLesson != null
                    ? _NextLessonCard(
                        subject: nextLesson.subject,
                        teacherName: nextLesson.teacherName,
                        when: _lessonWhen(nextLesson.date),
                        where: nextLesson.online
                            ? "Online"
                            : (nextLesson.location ?? "Uživo"),
                        onTap: () => Navigator.pushNamed(
                            context, BookingsScreen.routeName),
                      )
                    : _NoLessonCard(
                        onTap: () => Navigator.pushNamed(
                            context, SearchScreen.routeName),
                      ),
              ),
            if (isStudent) const SizedBox(height: 14),

            // Pretraga
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                readOnly: true,
                onTap: () {
                  Navigator.pushNamed(context, SearchScreen.routeName);
                },
                decoration: const InputDecoration(
                  hintText: "Predmet ili ime profesora",
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Baner
            SizedBox(
              height: 130,
              child: PageView.builder(
                key: ValueKey(_bannerCount),
                controller: _bannerController,
                itemCount: visibleBanners.length,
                onPageChanged: (index) {
                  setState(() => _bannerIndex = index);
                },
                itemBuilder: (context, index) {
                  final b = visibleBanners[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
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
                                  fontSize: 21,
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
                          SizedBox(
                            width: 90,
                            height: 90,
                            child: Image.asset(
                              b["image"],
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                b["icon"],
                                size: 52,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(visibleBanners.length, (i) {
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
              child: TitleTextWidget(label: "Šta učiš?", fontSize: 19),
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

            // Preporučeni profesori
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 4),
              child: Row(
                children: [
                  const Expanded(
                    child: TitleTextWidget(
                        label: "Preporučeni profesori", fontSize: 19),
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
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: recommended
                    .map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TeacherListTile(
                          name: t.name,
                          subject: t.subjects.first,
                          price: t.price,
                          rating: t.rating,
                          freeFirstLesson: bookingsProvider.isFreeFirstFor(
                            teacherOffersFree: t.freeFirstLesson,
                            teacherId: t.id,
                            studentId: user?.id,
                          ),
                          onTap: () => _openTeacher(t.id),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextLessonCard extends StatelessWidget {
  const _NextLessonCard({
    required this.subject,
    required this.teacherName,
    required this.when,
    required this.where,
    required this.onTap,
  });

  final String subject;
  final String teacherName;
  final String when;
  final String where;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.textDark,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "TVOJ SLEDEĆI ČAS",
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.3,
                        color: Color(0xFFE3CFD6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "$subject · $teacherName",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 13, color: Color(0xFFE3CFD6)),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            "$when · $where",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFFE3CFD6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoLessonCard extends StatelessWidget {
  const _NoLessonCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryTint,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.event_available_rounded,
                  color: AppColors.primary, size: 30),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Nemaš zakazanih časova",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onPrimaryTint,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Pronađi profesora i zakaži prvi čas",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.onPrimaryTint,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}