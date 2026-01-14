import 'package:bpa_2026_event_app/cores/primary/primary_textediting_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bpa_2026_event_app/home_screen.dart';
import 'package:bpa_2026_event_app/features/auth/presentation/login.dart';
import 'package:bpa_2026_event_app/features/auth/user_service.dart';

import '../../../cores/consts/consts.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final UserService _userService = UserService();

  bool isLoading = false;

  final controller = PrimaryTexteditingController();
  final schoolController = TextEditingController();

  List<String> schoolList = [];

  @override
  void initState() {
    super.initState();
    fetchSchools();
  }

  Future<void> fetchSchools() async {
    final schools = await _userService.fetchSchools();
    setState(() => schoolList = schools);
  }

  Color hexToColor(String hex) {
    return Color(int.parse('FF${hex.replaceAll("#", "")}', radix: 16));
  }

  Future<void> signUpUser() async {
    setState(() => isLoading = true);
    try {
      final schoolName = schoolController.text.trim();
      final schoolAdded = await _userService.signUp(
        name: controller.nameController.text.trim(),
        email: controller.emailController.text.trim(),
        password: controller.passwordController.text.trim(),
        schoolName: schoolName,
      );

      if (schoolAdded) {
        setState(() => schoolList.add(schoolName));
      }

      navigateToHome();
    } on FirebaseAuthException catch (e) {
      showError(e.message ?? 'Sign up failed');
    } catch (_) {
      showError('Something went wrong');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void navigateToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = hexToColor('#F15156');

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              Icon(Icons.groups, size: 80, color: themeColor),
              const SizedBox(height: 20),
              Text(
                'ClubConnect:',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: themeColor,
                ),
              ),
              Text(
                'Student Organization Hub',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: themeColor,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Sign up to get started',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),

              // Name
              _inputField(controller.nameController, 'Full Name', Icons.person),
              const SizedBox(height: 20),

              // School Autocomplete
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('School Name',
                      style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      return schoolList.where(
                        (school) => school
                            .toLowerCase()
                            .contains(textEditingValue.text.toLowerCase()),
                      );
                    },
                    fieldViewBuilder:
                        (context, controller, focusNode, onEditingComplete) {
                      controller.text = schoolController.text;
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        onChanged: (value) => schoolController.text = value,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.school),
                          hintText: 'Select or type your school',
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      );
                    },
                    onSelected: (selection) {
                      schoolController.text = selection;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Email + Password
              _inputField(controller.emailController, 'Email', Icons.email),
              const SizedBox(height: 20),
              _inputField(controller.passwordController, 'Password', Icons.lock,
                  obscure: true),
              const SizedBox(height: 30),

              // Sign up button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isLoading ? null : signUpUser,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Sign Up',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // Back to login link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account? '),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                      );
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
