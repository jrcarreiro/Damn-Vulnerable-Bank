import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  Future<void> _signup() async {
    final username = _username.text.trim();
    final password = _password.text.trim();
    try {
      final decrypted = await AppScope.api.postEncryptedRaw(
        '/api/user/register',
        {'username': username, 'password': password},
      );
      if (!mounted) {
        return;
      }
      showToast(context, 'User created$decrypted');
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      );
    } catch (_) {
      if (mounted) {
        showToast(context, 'You did something wrong');
      }
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(30),
          children: [
            BackControl(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
                );
              },
            ),
            const SizedBox(height: 50),
            const Text(
              'SIGNUP',
              style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 50),
            TextField(
              controller: _username,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(hintText: 'Enter Username'),
            ),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Enter Password'),
            ),
            const SizedBox(height: 30),
            Center(child: BankButton(label: 'Signup', onPressed: _signup)),
          ],
        ),
      ),
    );
  }
}
