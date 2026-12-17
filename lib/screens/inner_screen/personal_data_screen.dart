import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/consts/validator.dart';
import 'package:clario/providers/teachers_provider.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/auth/image_picker_widget.dart';
import 'package:clario/widgets/label_text.dart';

class PersonalDataScreen extends StatefulWidget {
  static const routeName = "/PersonalDataScreen";
  const PersonalDataScreen({super.key});

  @override
  State<PersonalDataScreen> createState() => _PersonalDataScreenState();
}

class _PersonalDataScreenState extends State<PersonalDataScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  Uint8List? _imageBytes;
  bool _removeImage = false;

  @override
  void initState() {
    final user = Provider.of<UserProvider>(context, listen: false).getUser;
    _nameController = TextEditingController(text: user?.name ?? "");
    _emailController = TextEditingController(text: user?.email ?? "");
    _imageBytes = user?.imageBytes;
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return;
    final bytes = await image.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _removeImage = false;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final teachersProvider =
        Provider.of<TeachersProvider>(context, listen: false);
    final name = _nameController.text.trim();

    final error = userProvider.updateProfile(
      name: name,
      email: _emailController.text.trim(),
      imageBytes: _imageBytes,
      removeImage: _removeImage,
    );

    if (error != null) {
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error,
        fct: () {},
      );
      return;
    }

    // Profesoru se menja ime i u ponudi
    final teacherId = userProvider.getUser?.teacherId;
    if (teacherId != null) teachersProvider.renameTeacher(teacherId, name);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Lični podaci su sačuvani."),
        backgroundColor: AppColors.textDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).getUser;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text("Lični podaci")),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Center(
                child: PickImageWidget(
                  imageBytes: _imageBytes,
                  function: () {
                    MyAppFunctions.imagePickerDialog(
                      context: context,
                      galleryFCT: _pickImage,
                      removeFCT: () => setState(() {
                        _imageBytes = null;
                        _removeImage = true;
                      }),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  user?.roleLabel ?? "",
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const LabelTextWidget(label: "Ime i prezime"),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: MyValidators.displayNameValidator,
              ),
              const SizedBox(height: 18),
              const LabelTextWidget(label: "Email adresa"),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: MyValidators.emailValidator,
              ),
              const SizedBox(height: 32),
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
                    "Sačuvaj izmene",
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