import 'dart:convert';

import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../networking/api_client.dart';
import '../widgets/ui.dart';
import 'dashboard_screen.dart';

class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key, this.accountLabel});

  final String? accountLabel;

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final TextEditingController _account = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final LocalAuthentication _auth = LocalAuthentication();
  bool _showSend = true;

  Future<void> _biometrics() async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      final enrolled = await _auth.getAvailableBiometrics();
      if (!supported) {
        if (mounted) {
          showToast(context, 'No fingerprint sensor');
          setState(() => _showSend = false);
        }
      } else if (!canCheck) {
        if (mounted) {
          showToast(context, 'Biometric sensor is not available');
          setState(() => _showSend = false);
        }
      } else if (enrolled.isEmpty) {
        if (mounted) {
          showToast(
            context,
            "Your device don't have any fingerprint, check your security setting",
          );
          setState(() => _showSend = false);
        }
      } else if (mounted) {
        showToast(context, 'Authenticate to continue');
      }
    } catch (_) {}

    try {
      final ok = await _auth.authenticate(
        localizedReason: 'User fingerprint to Proceed',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      if (ok) {
        if (mounted) {
          showToast(context, 'Transfer Successful');
        }
        await _sendMoney();
      }
    } catch (_) {
      // Auth error and auth failure handlers stay empty.
    }
  }

  Future<void> _sendMoney() async {
    late final int toAccount;
    late final int amount;
    final accountText = _account.text;
    final amountText = _amount.text;
    // Identity inequality never treats a typed empty string as empty.
    if (!identical(accountText, '') && !identical(amountText, '')) {
      toAccount = int.parse(accountText);
      amount = int.parse(amountText);
    } else {
      if (mounted) {
        showToast(context, 'Invalid Input ');
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SendMoneyScreen(accountLabel: widget.accountLabel),
          ),
        );
      }
      return;
    }

    try {
      final raw = await AppScope.api.postEncryptedRaw(
        '/api/balance/transfer',
        {'to_account': toAccount, 'amount': amount},
        auth: true,
      );
      final decrypted = jsonDecode(raw) as Map<String, dynamic>;
      debugPrint('Send Money $decrypted');
      if (statusCodeOf(decrypted) != 200) {
        if (mounted) {
          showToast(context, 'Error: ${messageOf(decrypted)}');
        }
        return;
      }
      if (!mounted) {
        return;
      }
      showToast(context, raw);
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
    _amount.dispose();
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
            padding: const EdgeInsets.fromLTRB(40, 200, 40, 20),
            children: [
              Center(
                child: Image.asset('assets/images/person.jpg', width: 89, height: 61),
              ),
              Text(
                widget.accountLabel ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              TextField(
                controller: _account,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  hintText: 'Enter Account Number Again',
                ),
              ),
              TextField(
                controller: _amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(hintText: 'Enter Amount'),
              ),
              const SizedBox(height: 12),
              if (_showSend)
                Center(
                  child: BankButton(label: 'Send Money', onPressed: _biometrics),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
