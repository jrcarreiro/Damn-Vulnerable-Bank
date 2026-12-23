import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';
import '../networking/api_client.dart';
import '../widgets/ui.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<_TransactionRow> _rows = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final decrypted = await AppScope.api.postNull('/api/transactions/view');
      if (statusCodeOf(decrypted) != 200) {
        if (mounted) {
          showToast(context, 'Error: ${messageOf(decrypted)}');
        }
        return;
      }
      final rows = <_TransactionRow>[];
      for (final item in dataListOf(decrypted)) {
        final row = item as Map<String, dynamic>;
        rows.add(
          _TransactionRow(
            from: 'From Account Number\t\t:${row['from_account']}',
            to: 'To    Account Number\t\t:${row['to_account']}',
            amount: 'Amount Sent\t\t:\$${row['amount']}',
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
            'You have no record to show',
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
              leading: Image.asset('assets/images/tick.jpg', width: 75),
              title: Text(row.from),
              subtitle: Text('${row.to}\n${row.amount}'),
            ),
          );
        },
      ),
    );
  }
}

class _TransactionRow {
  const _TransactionRow({
    required this.from,
    required this.to,
    required this.amount,
  });
  final String from;
  final String to;
  final String amount;
}
