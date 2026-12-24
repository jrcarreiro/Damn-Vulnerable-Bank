import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../widgets/ui.dart';
import 'dashboard_screen.dart';

class ApproveBeneficiaryScreen extends StatefulWidget {
  const ApproveBeneficiaryScreen({super.key, this.idLabel});

  final String? idLabel;

  @override
  State<ApproveBeneficiaryScreen> createState() =>
      _ApproveBeneficiaryScreenState();
}

class _ApproveBeneficiaryScreenState extends State<ApproveBeneficiaryScreen> {
  final TextEditingController _id = TextEditingController();

  Future<void> _approve() async {
    final parsed = int.parse(_id.text);
    try {
      final decrypted = await AppScope.api.postEncryptedRaw(
        '/api/beneficiary/approve',
        {'id': parsed},
        auth: true,
      );
      if (!mounted) {
        return;
      }
      showToast(context, decrypted);
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
      );
    } catch (_) {
      if (mounted) {
        showToast(context, 'Something went wrong');
      }
    }
  }

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(40, 200, 40, 20),
          children: [
            Center(
              child: Image.asset('assets/images/person.jpg', width: 89, height: 61),
            ),
            Text(
              widget.idLabel ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: _id,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  const InputDecoration(hintText: 'Enter Account ID Again'),
            ),
            const SizedBox(height: 12),
            Center(
              child: BankButton(
                label: 'Approve Benificiary ',
                onPressed: _approve,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
