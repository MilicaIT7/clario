import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/models/teacher_model.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/widgets/label_text.dart';

class TeacherOfferScreen extends StatefulWidget {
  const TeacherOfferScreen({super.key});

  @override
  State<TeacherOfferScreen> createState() => _TeacherOfferScreenState();
}

class _TeacherOfferScreenState extends State<TeacherOfferScreen> {
  static const List<String> _subjectOptions = [
    "Matematika",
    "Fizika",
    "Hemija",
    "Biologija",
    "Engleski jezik",
    "Nemački jezik",
    "Srpski jezik",
    "Književnost",
    "Istorija",
    "Geografija",
    "Programiranje",
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceController;
  late final TextEditingController _cityController;
  late final TextEditingController _bioController;

  final Set<String> _subjects = {};
  final List<String> _hours = [];
  bool _inPerson = true;
  bool _online = false;
  bool _freeFirst = false;
  bool _loaded = false;
  String? _error;

  @override
  void initState() {
    _priceController = TextEditingController();
    _cityController = TextEditingController();
    _bioController = TextEditingController();
    super.initState();
  }

  @override
  void didChangeDependencies() {
    // Ako profesor već ima ponudu, popuni formu njegovim podacima
    if (!_loaded) {
      final user = Provider.of<UserProvider>(context, listen: false).getUser;
      final teacher = Provider.of<TeachersProvider>(context, listen: false)
          .findById(user?.teacherId ?? "");
      if (teacher != null) {
        _subjects.addAll(teacher.subjects);
        _hours.addAll(teacher.hours);
        _priceController.text = teacher.price.toString();
        _cityController.text = teacher.inPerson ? teacher.city : "";
        _bioController.text = teacher.bio;
        _inPerson = teacher.inPerson;
        _online = teacher.online;
        _freeFirst = teacher.freeFirstLesson;
      }
      _loaded = true;
    }
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  Future<void> _addHour() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 17, minute: 0),
      helpText: "Izaberi vreme termina",
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    final hour = "${_two(picked.hour)}:${_two(picked.minute)}";
    if (_hours.contains(hour)) return;
    setState(() {
      _hours.add(hour);
      _hours.sort();
      _error = null;
    });
  }

  void _save() {
    final isValid = _formKey.currentState!.validate();

    String? error;
    if (_subjects.isEmpty) {
      error = "Izaberi bar jedan predmet.";
    } else if (!_inPerson && !_online) {
      error = "Izaberi bar jedan način održavanja.";
    } else if (_hours.isEmpty) {
      error = "Dodaj bar jedan slobodan termin.";
    }
    setState(() => _error = error);
    if (!isValid || error != null) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final teachersProvider =
        Provider.of<TeachersProvider>(context, listen: false);
    final user = userProvider.getUser!;
    final existing = teachersProvider.findById(user.teacherId ?? "");

    final teacher = TeacherModel(
      id: existing?.id ?? "t${DateTime.now().microsecondsSinceEpoch}",
      name: user.name,
      subjects: _subjects.toList(),
      city: _inPerson
          ? _cityController.text.trim()
          : (existing?.city ?? "Online"),
      price: int.parse(_priceController.text.trim()),
      rating: existing?.rating ?? 0,
      lessonsCount: existing?.lessonsCount ?? 0,
      freeFirstLesson: _freeFirst,
      inPerson: _inPerson,
      online: _online,
      hours: List<String>.from(_hours),
      bio: _bioController.text.trim(),
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    teachersProvider.upsertTeacher(teacher);
    if (existing == null) userProvider.setTeacherId(teacher.id);

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(existing == null
            ? "Ponuda je sačuvana. Učenici sada mogu da te pronađu."
            : "Izmene su sačuvane."),
        backgroundColor: AppColors.textDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: LabelTextWidget(label: title),
    );
  }

  Widget _switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.primary,
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).getUser;
    final isNew = user?.teacherId == null;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text("Moja ponuda")),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              // Napomena za novog profesora
              if (isNew)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          color: AppColors.primary),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Popuni ponudu i sačuvaj je. Tvoj profil će odmah biti vidljiv učenicima.",
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.onPrimaryTint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Predmeti
              _section("Predmeti koje predajem"),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _subjectOptions.map((s) {
                  final selected = _subjects.contains(s);
                  return GestureDetector(
                    onTap: () => setState(() {
                      selected ? _subjects.remove(s) : _subjects.add(s);
                      _error = null;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color:
                            selected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              selected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        s,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.normal,
                          color: selected ? Colors.white : AppColors.textDark,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              // Cena
              _section("Cena časa"),
              TextFormField(
                controller: _priceController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: "npr. 1500",
                  prefixIcon: Icon(Icons.payments_outlined),
                  suffixText: "RSD",
                ),
                validator: (value) {
                  final v = int.tryParse((value ?? "").trim());
                  if (v == null) return "Unesi cenu u dinarima";
                  if (v <= 0 || v > 20000) {
                    return "Cena mora biti između 1 i 20.000 RSD";
                  }
                  return null;
                },
              ),

              // Način održavanja
              _section("Način održavanja"),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _switchTile(
                      title: "Uživo",
                      subtitle: "Časovi na adresi u tvom gradu",
                      value: _inPerson,
                      onChanged: (v) => setState(() {
                        _inPerson = v;
                        _error = null;
                      }),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _switchTile(
                      title: "Online",
                      subtitle: "Časovi preko video poziva",
                      value: _online,
                      onChanged: (v) => setState(() {
                        _online = v;
                        _error = null;
                      }),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _switchTile(
                      title: "Prvi čas besplatan",
                      subtitle: "Važi za prvi čas svakog novog učenika",
                      value: _freeFirst,
                      onChanged: (v) => setState(() => _freeFirst = v),
                    ),
                  ],
                ),
              ),

              // Grad (samo za časove uživo)
              if (_inPerson) ...[
                _section("Grad"),
                TextFormField(
                  controller: _cityController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(
                    hintText: "npr. Novi Sad",
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if (!_inPerson) return null;
                    if ((value ?? "").trim().length < 2) {
                      return "Unesi grad";
                    }
                    return null;
                  },
                ),
              ],

              // O meni
              _section("O meni"),
              TextFormField(
                controller: _bioController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                maxLines: 5,
                minLines: 3,
                maxLength: 300,
                decoration: const InputDecoration(
                  hintText:
                      "Kratko predstavi sebe, svoje iskustvo i kako držiš časove.",
                ),
                validator: (value) {
                  if ((value ?? "").trim().length < 20) {
                    return "Napiši bar 20 karaktera";
                  }
                  return null;
                },
              ),

              // Slobodni termini
              _section("Slobodni termini"),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ..._hours.map(
                    (h) => Container(
                      padding: const EdgeInsets.only(
                          left: 12, top: 4, bottom: 4, right: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            h,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onPrimaryTint,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: "Ukloni termin",
                            icon: const Icon(Icons.close_rounded,
                                size: 16, color: AppColors.onPrimaryTint),
                            onPressed: () =>
                                setState(() => _hours.remove(h)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ActionChip(
                    onPressed: _addHour,
                    avatar: const Icon(Icons.add_rounded,
                        size: 18, color: AppColors.primary),
                    label: const Text("Dodaj termin"),
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.primary),
                    labelStyle: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                "Termini važe za svaki dan u narednih 7 dana.",
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),

              // Greška
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 24),

              // Sačuvaj
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Sačuvaj ponudu",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}