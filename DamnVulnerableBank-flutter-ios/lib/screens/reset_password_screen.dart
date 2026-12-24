import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../widgets/ui.dart';
import 'login_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _oldPassword = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  Future<void> _reset() async {
    final oldPassword = _oldPassword.text.trim();
    final newPassword = _newPassword.text.trim();
    final confirm = _confirmPassword.text.trim();
    if (newPassword != confirm) {
      showToast(context, 'Something Entered Password is Different');
      return;
    }
    try {
      await AppScope.api.postEncryptedHttpSuccess(
        '/api/user/change-password',
        {'password': oldPassword, 'new_password': newPassword},
        auth: true,
      );
      await AppScope.store.setLoggedIn(false);
      if (!mounted) {
        return;
      }
      showToast(context, 'Done');
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      );
    } catch (_) {
      if (mounted) {
        showToast(context, 'Something went wrong');
      }
    }
  }

  @override
  void dispose() {
    _oldPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(30),
          children: [
            const BackControl(onPressed: _noop),
            const SizedBox(height: 50),
            const Text(
              'PASSWORD RESET',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 50),
            TextField(
              controller: _oldPassword,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Enter Old Password'),
            ),
            TextField(
              controller: _newPassword,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Enter New Password'),
            ),
            TextField(
              controller: _confirmPassword,
              obscureText: true,
              decoration:
                  const InputDecoration(hintText: 'Enter Password Again'),
            ),
            const SizedBox(height: 30),
            Center(child: BankButton(label: 'Login', onPressed: _reset)),
          ],
        ),
      ),
    );
  }
}

void _noop() {}
