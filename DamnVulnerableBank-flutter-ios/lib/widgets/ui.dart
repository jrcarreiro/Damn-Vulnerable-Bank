import 'dart:io';

import 'package:material_ui/material_ui.dart';

const Color bankBlue = Color(0xFF21DFF4);
const Color bankAccent = Color(0xFF2196F3);

void showToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
  );
}

Future<void> confirmExit(BuildContext context) async {
  final shouldExit = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Really Exit?'),
        content: const Text('Are you sure you want to exit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      );
    },
  );
  if (shouldExit == true) {
    exit(0);
  }
}

void leaveCurrentScreen(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
    return;
  }
  navigator.pushReplacement(
    MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: SizedBox.expand()),
    ),
  );
}

class BankButton extends StatelessWidget {
  const BankButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.foreground,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: bankAccent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      onPressed: onPressed,
      child: Text(label, style: TextStyle(color: foreground ?? Colors.white)),
    );
  }
}

class BackControl extends StatelessWidget {
  const BackControl({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        icon: const Icon(Icons.close),
        onPressed: onPressed,
      ),
    );
  }
}
