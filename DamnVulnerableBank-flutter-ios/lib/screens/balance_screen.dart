import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../networking/api_client.dart';
import '../widgets/ui.dart';

class BalanceScreen extends StatefulWidget {
  const BalanceScreen({super.key});

  @override
  State<BalanceScreen> createState() => _BalanceScreenState();
}

class _BalanceScreenState extends State<BalanceScreen> {
  String _label = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final decrypted = await AppScope.api.postNull('/api/balance/view');
      if (statusCodeOf(decrypted) != 200) {
        if (mounted) {
          showToast(context, 'Error: ${messageOf(decrypted)}');
        }
        return;
      }
      final data = decrypted['data'] as Map<String, dynamic>;
      // account_number is read and never shown, matching Android.
      data['account_number'].toString();
      final balance = data['balance'].toString();
      if (!mounted) {
        return;
      }
      setState(() {
        _label = 'Your Balance is \$$balance';
      });
    } catch (_) {
      // Android network error handler stays empty.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
          child: Column(
            children: [
              Image.asset('assets/images/wall.png', height: 155, fit: BoxFit.cover),
              const SizedBox(height: 20),
              Text(
                _label,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
