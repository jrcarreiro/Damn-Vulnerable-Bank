import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../networking/api_client.dart';
import '../widgets/ui.dart';
import 'dashboard_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _busy = false;

  Future<void> _login() async {
    setState(() => _busy = true);
    final username = _username.text.trim();
    final password = _password.text.trim();
    try {
      final decrypted = await AppScope.api.postEncrypted(
        '/api/user/login',
        {'username': username, 'password': password},
      );
      if (statusCodeOf(decrypted) != 200) {
        if (mounted) {
          showToast(context, 'Error: ${messageOf(decrypted)}');
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
          );
        }
        return;
      }
      final data = decrypted['data'] as Map<String, dynamic>;
      final token = data['accessToken'].toString();
      debugPrint('accesstoken $token');
      await AppScope.store.setAccessToken(token);
      await AppScope.store.setLoggedIn(true);
      if (!mounted) {
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
      );
    } catch (_) {
      if (mounted) {
        showToast(context, 'Something went wrong');
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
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
              'LOGIN',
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
            if (_busy) const LinearProgressIndicator(),
            const SizedBox(height: 30),
            Center(child: BankButton(label: 'Login', onPressed: _login)),
          ],
        ),
      ),
    );
  }
}
