import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../networking/api_client.dart';
import '../widgets/ui.dart';

class ViewBeneficiariesScreen extends StatefulWidget {
  const ViewBeneficiariesScreen({super.key});

  @override
  State<ViewBeneficiariesScreen> createState() =>
      _ViewBeneficiariesScreenState();
}

class _ViewBeneficiariesScreenState extends State<ViewBeneficiariesScreen> {
  List<_BeneficiaryRow> _rows = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final decrypted = await AppScope.api.postNull('/api/beneficiary/view');
      if (statusCodeOf(decrypted) != 200) {
        if (mounted) {
          showToast(context, 'Error: ${messageOf(decrypted)}');
        }
        return;
      }
      final rows = <_BeneficiaryRow>[];
      for (final item in dataListOf(decrypted)) {
        final row = item as Map<String, dynamic>;
        rows.add(
          _BeneficiaryRow(
            account:
                'Account Number\n${row['beneficiary_account_number']}\n\n',
            approved:
                '\n\nAccount Approved By Admin\n${row['approved']}',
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
            'You have no active benificiaries to show',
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
              subtitle: Text(row.approved),
              onTap: () {},
            ),
          );
        },
      ),
    );
  }
}

class _BeneficiaryRow {
  const _BeneficiaryRow({required this.account, required this.approved});
  final String account;
  final String approved;
}
