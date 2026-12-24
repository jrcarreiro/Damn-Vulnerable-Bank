import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../crypto/encrypt_decrypt.dart';
import '../security/runtime_checks.dart';
import '../widgets/ui.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _apiUrl = TextEditingController();
  String _healthLabel = 'Health Check';
  Color _healthColor = Colors.white;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _bootstrap();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    if (isCurrent) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    }
  }

  Future<void> _bootstrap() async {
    if (await RuntimeChecks.isDebuggerAttached()) {
      if (mounted) {
        showToast(context, 'Debug from vm');
      }
    }
    if (await RuntimeChecks.isSimulator()) {
      if (mounted) {
        showToast(context, 'Emulator Detected');
      }
    }
    if (RuntimeChecks.isDebugBuild()) {
      if (mounted) {
        showToast(context, 'Debbuger is Running');
      }
    }
    if (await RuntimeChecks.isJailbroken()) {
      if (mounted) {
        showToast(context, 'Phone is Rooted');
        leaveCurrentScreen(context);
      }
      return;
    }
    final frida = await RuntimeChecks.isFridaRunning();
    if (frida) {
      debugPrint('FRIDA CHECK FRIDA Server DETECTED');
      if (mounted) {
        showToast(context, 'Frida is running');
        leaveCurrentScreen(context);
      }
      return;
    }
    debugPrint('FRIDA CHECK FRIDA Server NOT RUNNING');
    if (mounted) {
      showToast(context, 'Frida is NOT running');
    }
    if (await AppScope.store.isLoggedIn()) {
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
      );
    }
  }

  Future<void> _healthCheck() async {
    final api = _apiUrl.text.trim();
    await AppScope.store.setApiUrl(api);
    const blob =
        'GmdBWksdEwAZFAlLVEdDX1FKS0JtQU1DHggaBkNXQQFjTkdBTUMJBgMCFQUIFA5MXUFPDxUdBg4PCkNWY05HQU1DFAYaDwgDBlhTTkUSAgwfHQcJBk9rWkkTbRw=';
    try {
      final decrypted = EncryptDecrypt.decrypt(blob);
      debugPrint('DECRYPTING: ${json.decode(decrypted)}');
    } catch (error) {
      debugPrint('DECRYPTING: $error');
    }
    try {
      final response = await AppScope.api.getHealth();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        setState(() {
          _healthLabel = 'Api is Up';
          _healthColor = Colors.green;
        });
      } else {
        setState(() {
          _healthLabel = 'Api is Down';
          _healthColor = Colors.red;
        });
      }
    } catch (_) {
      setState(() {
        _healthLabel = 'Api is Down';
        _healthColor = Colors.red;
      });
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    _apiUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          confirmExit(context);
        }
      },
      child: Scaffold(
        backgroundColor: bankBlue,
        body: ListView(
          padding: const EdgeInsets.all(30),
          children: [
            Image.asset('assets/images/bn.jpg', height: 270, fit: BoxFit.cover),
            const SizedBox(height: 30),
            const Text(
              'Welcome to Vulnerable Bank',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 35, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 35),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BankButton(
                  label: 'Login',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 16),
                BankButton(
                  label: 'Signup',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SignupScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 25),
            TextField(
              controller: _apiUrl,
              decoration: const InputDecoration(
                hintText: 'API URL  e.g http://127.0.0.1:8000',
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: BankButton(
                label: _healthLabel,
                foreground: _healthColor,
                onPressed: _healthCheck,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
