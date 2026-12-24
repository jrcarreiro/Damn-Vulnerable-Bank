import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:material_ui/material_ui.dart';

import 'deeplink/deep_link.dart';
import 'screens/balance_screen.dart';
import 'screens/currency_rates_screen.dart';
import 'screens/send_money_screen.dart';
import 'screens/splash_screen.dart';

class BankApp extends StatefulWidget {
  const BankApp({super.key, this.initialLink});

  final Uri? initialLink;

  @override
  State<BankApp> createState() => _BankAppState();
}

class _BankAppState extends State<BankApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _linkSub = AppLinks().uriLinkStream.listen(_openWarmLink);
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  void _openWarmLink(Uri uri) {
    final target = parseDeepLink(uri);
    if (!target.isColdStartTarget) {
      return;
    }
    final navigator = _navigatorKey.currentState;
    if (navigator == null) {
      return;
    }
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => screenForDeepLink(target)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = parseDeepLink(widget.initialLink);
    return MaterialApp(
      title: 'DamnVulnerableBank',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      home: initial.isColdStartTarget
          ? screenForDeepLink(initial)
          : const SplashScreen(),
    );
  }
}

Widget screenForDeepLink(DeepLinkTarget target) {
  switch (target.kind) {
    case DeepLinkKind.balance:
      return const BalanceScreen();
    case DeepLinkKind.transfer:
      return const SendMoneyScreen();
    case DeepLinkKind.currency:
      return CurrencyRatesScreen(launch: target);
    case DeepLinkKind.none:
      return const SplashScreen();
  }
}
