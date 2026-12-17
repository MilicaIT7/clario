import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:clario/consts/app_colors.dart';
import 'package:clario/consts/validator.dart';
import 'package:clario/providers/user_provider.dart';
import 'package:clario/screens/auth/register.dart';
import 'package:clario/screens/root_screen.dart';
import 'package:clario/services/my_app_functions.dart';
import 'package:clario/widgets/label_text.dart';
import 'package:clario/widgets/subtitle_text.dart';
import 'package:clario/widgets/title_text.dart';
import 'package:clario/screens/auth/forgot_password.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = "/LoginScreen";
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool obscureText = true;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;
  final _formkey = GlobalKey<FormState>();

  @override
  void initState() {
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loginFct() async {
    final isValid = _formkey.currentState!.validate();
    FocusScope.of(context).unfocus();
    if (!isValid) return;

    final error = Provider.of<UserProvider>(context, listen: false).login(
      email: _emailController.text.trim(),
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
                const SizedBox(height: 12),
                const LabelTextWidget(label: "Clario"),
                const SizedBox(height: 6),
                const TitleTextWidget(label: "Dobro došli nazad", fontSize: 28),
                const SizedBox(height: 6),
                const SubtitleTextWidget(
                  label: "Prijavi se i zakaži svoj sledeći čas.",
                ),
                const SizedBox(height: 32),
                Form(
                  key: _formkey,
                  child: Column(
                    children: [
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
                        textInputAction: TextInputAction.done,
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
                        onFieldSubmitted: (_) => _loginFct(),
                        validator: MyValidators.passwordValidator,
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pushNamed(
                        context, ForgotPasswordScreen.routeName),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textMuted,
                    ),
                    child: const Text("Zaboravljena lozinka?"),
                  ),
                ),
                const SizedBox(height: 8),

                // Prijavi se
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loginFct,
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
                      "Prijavi se",
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Nastavi kao gost
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(
                          context, RootScreen.routeName);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textDark,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Nastavi kao gost"),
                  ),
                ),
                const SizedBox(height: 24),

                // Registracija
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SubtitleTextWidget(
                      label: "Nemaš nalog?",
                      fontSize: 14,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, RegisterScreen.routeName);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                      ),
                      child: const Text(
                        "Registruj se",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}