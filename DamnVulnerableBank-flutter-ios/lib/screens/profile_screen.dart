import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../networking/api_client.dart';
import '../widgets/ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = '';
  String _account = '';
  String _balance = '';
  String _admin = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final decrypted = await AppScope.api.postNull('/api/user/profile');
      if (statusCodeOf(decrypted) != 200) {
        if (mounted) {
          showToast(context, 'Error: ${messageOf(decrypted)}');
        }
        return;
      }
      final data = decrypted['data'] as Map<String, dynamic>;
      final username = data['username'].toString();
      final accountNumber = data['account_number'].toString();
      final balance = data['balance'].toString();
      data['is_admin'].toString();
      // Android identity equality never matches, so the label is always No.
      if (!mounted) {
        return;
      }
      setState(() {
        _name = 'Name:\t\t$username';
        _account = 'Account Number:\t\t$accountNumber';
        _balance = 'Balance:\t\t\$$balance';
        _admin = 'Admin:\t\tNo';
      });
    } catch (_) {
      // Android network error handler stays empty.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Image.asset('assets/images/myprofile.png', height: 155),
            const SizedBox(height: 20),
            const Text(
              '   My Profile',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            Text(_name, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            Text(_account, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            Text(_balance, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            Text(_admin, style: const TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
