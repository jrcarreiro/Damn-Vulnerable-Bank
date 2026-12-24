import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../security/runtime_checks.dart';
import '../widgets/ui.dart';
import 'add_beneficiary_screen.dart';
import 'balance_screen.dart';
import 'currency_rates_screen.dart';
import 'home_screen.dart';
import 'pending_beneficiaries_screen.dart';
import 'profile_screen.dart';
import 'reset_password_screen.dart';
import 'transactions_screen.dart';
import 'transfer_picker_screen.dart';
import 'view_beneficiaries_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _checkRoot();
  }

  Future<void> _checkRoot() async {
    if (await RuntimeChecks.isJailbroken()) {
      if (!mounted) {
        return;
      }
      showToast(context, 'Phone is Rooted');
      leaveCurrentScreen(context);
    }
  }

  Future<void> _logout() async {
    await AppScope.store.setLoggedIn(false);
    if (!mounted) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }

  void _open(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tiles = <_Tile>[
      _Tile('Add Benificiary', 'assets/images/addbenif.png',
          () => _open(const AddBeneficiaryScreen())),
      _Tile('View Benificiary', 'assets/images/benifc.png',
          () => _open(const ViewBeneficiariesScreen())),
      _Tile('My Balance', 'assets/images/balance.png',
          () => _open(const BalanceScreen())),
      _Tile('Transfer Money', 'assets/images/sends.jpg',
          () => _open(const TransferPickerScreen())),
      _Tile('Transactions', 'assets/images/transactn.png',
          () => _open(const TransactionsScreen())),
      _Tile('Approve Benf', 'assets/images/appr.png',
          () => _open(const PendingBeneficiariesScreen())),
      _Tile('Currency Rates', 'assets/images/rates.png',
          () => _open(const CurrencyRatesScreen())),
      _Tile('Password Reset', 'assets/images/passrest.png',
          () => _open(const ResetPasswordScreen())),
      _Tile('My Profile', 'assets/images/addben.png',
          () => _open(const ProfileScreen())),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          confirmExit(context);
        }
      },
      child: Scaffold(
        backgroundColor: bankBlue,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(10),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'DASHBOARD',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    BankButton(label: 'Logout', onPressed: _logout),
                  ],
                ),
              ),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final tile in tiles)
                    Card(
                      margin: const EdgeInsets.all(12),
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        onTap: tile.onTap,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(tile.asset, width: 80, height: 80),
                              const SizedBox(height: 12),
                              Text(
                                tile.label,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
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
}

class _Tile {
  const _Tile(this.label, this.asset, this.onTap);
  final String label;
  final String asset;
  final VoidCallback onTap;
}
