import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/consts/validator.dart';
import 'package:clario/models/user_model.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/screens/root_screen.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/auth/image_picker_widget.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';

class RegisterScreen extends StatefulWidget {
  static const routeName = "/RegisterScreen";
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool obscureText = true;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _repeatPasswordController;
  late final FocusNode _nameFocusNode;
  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;
  late final FocusNode _repeatPasswordFocusNode;
  final _formkey = GlobalKey<FormState>();

  Uint8List? _pickedImageBytes;
  String _role = "student"; // "student" ili "teacher"

  @override
  void initState() {
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _repeatPasswordController = TextEditingController();
    _nameFocusNode = FocusNode();
    _emailFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
    _repeatPasswordFocusNode = FocusNode();
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _repeatPasswordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    final bytes = await image.readAsBytes();
    setState(() => _pickedImageBytes = bytes);
  }

  Future<void> _registerFct() async {
    final isValid = _formkey.currentState!.validate();
    FocusScope.of(context).unfocus();
    if (!isValid) return;

    final error = Provider.of<UserProvider>(context, listen: false).register(
      user: UserModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        role: _role,
        imageBytes: _pickedImageBytes,
      ),
      password: _passwordController.text,
    );

    if (error != null) {
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error,
        fct: () {},
      );
      return;
    }

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      RootScreen.routeName,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TitleTextWidget(label: "Napravi nalog", fontSize: 28),
                const SizedBox(height: 6),
                const SubtitleTextWidget(
                  label: "Izaberi da li si učenik ili profesor.",
                ),
                const SizedBox(height: 24),

                // Slika
                Center(
                  child: PickImageWidget(
                    imageBytes: _pickedImageBytes,
                    function: () {
                      MyAppFunctions.imagePickerDialog(
                        context: context,
                        galleryFCT: _pickImage,
                        removeFCT: () {
                          setState(() => _pickedImageBytes = null);
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Uloga
                Row(
                  children: [
                    Expanded(
                      child: _RoleCard(
                        icon: Icons.school_outlined,
                        title: "Učenik",
                        subtitle: "Zakazujem časove",
                        selected: _role == "student",
                        onTap: () => setState(() => _role = "student"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RoleCard(
                        icon: Icons.co_present_outlined,
                        title: "Profesor",
                        subtitle: "Držim časove",
                        selected: _role == "teacher",
                        onTap: () => setState(() => _role = "teacher"),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Polja
                Form(
                  key: _formkey,
                  child: Column(
                    children: [
                      // Ime i prezime
                      TextFormField(
                        controller: _nameController,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        focusNode: _nameFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.name,
                        decoration: const InputDecoration(
                          hintText: "Ime i prezime",
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        onFieldSubmitted: (_) => FocusScope.of(context)
                            .requestFocus(_emailFocusNode),
                        validator: MyValidators.displayNameValidator,
                      ),
                      const SizedBox(height: 14),

                      // Email
                      TextFormField(
                        controller: _emailController,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        focusNode: _emailFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: "Email adresa",
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                        onFieldSubmitted: (value) {
                          // Prelazi na lozinku samo ako je mejl ispravan
                          if (MyValidators.emailValidator(value) == null) {
                            FocusScope.of(context)
                                .requestFocus(_passwordFocusNode);
                          } else {
                            FocusScope.of(context)
                                .requestFocus(_emailFocusNode);
                          }
                        },
                        validator: MyValidators.emailValidator,
                      ),
                      const SizedBox(height: 14),

                      // Lozinka
                      TextFormField(
                        controller: _passwordController,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        focusNode: _passwordFocusNode,
                        textInputAction: TextInputAction.next,
                        obscureText: obscureText,
                        decoration: InputDecoration(
                          hintText: "Lozinka",
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() => obscureText = !obscureText);
                            },
                            icon: Icon(
                              obscureText
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        onFieldSubmitted: (_) => FocusScope.of(context)
                            .requestFocus(_repeatPasswordFocusNode),
                        validator: MyValidators.passwordValidator,
                      ),
                      const SizedBox(height: 14),

                      // Ponovi lozinku
                      TextFormField(
                        controller: _repeatPasswordController,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        focusNode: _repeatPasswordFocusNode,
                        textInputAction: TextInputAction.done,
                        obscureText: obscureText,
                        decoration: const InputDecoration(
                          hintText: "Ponovi lozinku",
                          prefixIcon: Icon(Icons.lock_outline_rounded),
                        ),
                        onFieldSubmitted: (_) => _registerFct(),
                        validator: (value) =>
                            MyValidators.repeatPasswordValidator(
                          value: value,
                          password: _passwordController.text,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Registruj se
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _registerFct,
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
                      "Registruj se",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTint : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}