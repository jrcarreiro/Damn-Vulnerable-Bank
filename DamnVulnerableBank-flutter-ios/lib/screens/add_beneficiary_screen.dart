import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../widgets/ui.dart';
import 'dashboard_screen.dart';

class AddBeneficiaryScreen extends StatefulWidget {
  const AddBeneficiaryScreen({super.key});

  @override
  State<AddBeneficiaryScreen> createState() => _AddBeneficiaryScreenState();
}

class _AddBeneficiaryScreenState extends State<AddBeneficiaryScreen> {
  final TextEditingController _account = TextEditingController();

  Future<void> _add() async {
    final account = _account.text.trim();
    try {
      final decrypted = await AppScope.api.postEncryptedRaw(
        '/api/beneficiary/add',
        {'account_number': account},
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
    _account.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/shadow.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(40, 192, 40, 20),
            children: [
              const Text(
                'Enter Account Number',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              TextField(controller: _account),
              const SizedBox(height: 20),
              Center(
                child: BankButton(label: 'Add Benificiary', onPressed: _add),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
