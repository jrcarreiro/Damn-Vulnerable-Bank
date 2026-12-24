import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../networking/api_client.dart';
import '../widgets/ui.dart';
import 'approve_beneficiary_screen.dart';

class PendingBeneficiariesScreen extends StatefulWidget {
  const PendingBeneficiariesScreen({super.key});

  @override
  State<PendingBeneficiariesScreen> createState() =>
      _PendingBeneficiariesScreenState();
}

class _PendingBeneficiariesScreenState
    extends State<PendingBeneficiariesScreen> {
  List<_PendingRow> _rows = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final decrypted = await AppScope.api.postNull('/api/beneficiary/pending');
      debugPrint('Pending Beneficiary $decrypted');
      if (statusCodeOf(decrypted) != 200) {
        if (mounted) {
          showToast(context, 'Error: ${messageOf(decrypted)}');
        }
        return;
      }
      final rows = <_PendingRow>[];
      for (final item in dataListOf(decrypted)) {
        final row = item as Map<String, dynamic>;
        rows.add(
          _PendingRow(
            account: 'Account Number\t\t:${row['account_number']}',
            beneficiary:
                'Benificiary Account Number\t\t:${row['beneficiary_account_number']}\n',
            id: 'ID\t\t:${row['id']}',
          ),
        );
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _rows = rows;
        _loaded = true;
      });
    } catch (_) {
      if (mounted) {
        showToast(context, 'Something went wrong');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loaded && _rows.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Requires Admin access or currently no records to show',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 30),
          ),
        ),
      );
    }
    return Scaffold(
      body: ListView.builder(
        itemCount: _rows.length,
        itemBuilder: (context, index) {
          final row = _rows[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              leading: Image.asset('assets/images/person.jpg', width: 75),
              title: Text(row.account),
              subtitle: Text('${row.beneficiary}${row.id}'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ApproveBeneficiaryScreen(idLabel: row.id),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _PendingRow {
  const _PendingRow({
    required this.account,
    required this.beneficiary,
    required this.id,
  });
  final String account;
  final String beneficiary;
  final String id;
}
